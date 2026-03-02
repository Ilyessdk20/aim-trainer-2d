/**
 * Aim Trainer 2D - Jeu d'entraînement à la visée
 * Développé avec Processing
 * @author Ilyes Sedkaoui
 */

// Variables globales
ArrayList<Target> targets;
int score = 0;
int missed = 0;
int level = 1;
int targetSpeed = 2;
float targetSize = 50;
int spawnRate = 60;
int frameCounter = 0;
boolean gameOver = false;
boolean gameStarted = false;

// Configuration
int maxMissed = 5;
color[] levelColors = {#FF6B6B, #4ECDC4, #45B7D1, #96CEB4, #FFEAA7};

void setup() {
  size(800, 600);
  targets = new ArrayList<Target>();
  textAlign(CENTER, CENTER);
  noCursor();
}

void draw() {
  background(30, 30, 40);
  
  if (!gameStarted) {
    drawStartScreen();
  } else if (gameOver) {
    drawGameOver();
  } else {
    playGame();
  }
  
  // Curseur personnalisé
  drawCrosshair();
}

void drawStartScreen() {
  fill(255);
  textSize(48);
  text("AIM TRAINER 2D", width/2, height/3);
  
  textSize(24);
  fill(200);
  text("Cliquez sur les cibles avant qu'elles disparaissent", width/2, height/2);
  
  textSize(20);
  fill(#4ECDC4);
  text("Cliquez pour commencer", width/2, height*2/3);
}

void playGame() {
  frameCounter++;
  
  // Spawn des cibles
  if (frameCounter % spawnRate == 0) {
    spawnTarget();
  }
  
  // Mise à jour et affichage des cibles
  for (int i = targets.size() - 1; i >= 0; i--) {
    Target t = targets.get(i);
    t.update();
    t.display();
    
    if (t.isExpired()) {
      targets.remove(i);
      missed++;
      if (missed >= maxMissed) {
        gameOver = true;
      }
    }
  }
  
  // Interface
  drawHUD();
  
  // Augmentation de la difficulté
  updateDifficulty();
}

void spawnTarget() {
  float x = random(targetSize, width - targetSize);
  float y = random(targetSize + 60, height - targetSize);
  targets.add(new Target(x, y, targetSize, targetSpeed));
}

void drawHUD() {
  fill(255);
  textSize(20);
  textAlign(LEFT, TOP);
  text("Score: " + score, 20, 20);
  text("Niveau: " + level, 20, 45);
  
  textAlign(RIGHT, TOP);
  text("Ratés: " + missed + "/" + maxMissed, width - 20, 20);
  
  // Barre de progression niveau
  fill(50);
  rect(width/2 - 100, 15, 200, 20, 5);
  fill(levelColors[level % levelColors.length]);
  float progress = (score % 10) / 10.0;
  rect(width/2 - 100, 15, 200 * progress, 20, 5);
}

void updateDifficulty() {
  int newLevel = score / 10 + 1;
  if (newLevel > level) {
    level = newLevel;
    targetSpeed = min(targetSpeed + 1, 8);
    targetSize = max(targetSize - 3, 25);
    spawnRate = max(spawnRate - 5, 20);
  }
}

void drawGameOver() {
  fill(255, 0, 0);
  textSize(48);
  textAlign(CENTER, CENTER);
  text("GAME OVER", width/2, height/3);
  
  fill(255);
  textSize(24);
  text("Score final: " + score, width/2, height/2);
  text("Niveau atteint: " + level, width/2, height/2 + 40);
  
  fill(#4ECDC4);
  textSize(20);
  text("Cliquez pour rejouer", width/2, height*2/3);
}

void drawCrosshair() {
  stroke(#FF6B6B);
  strokeWeight(2);
  noFill();
  
  // Cercle extérieur
  ellipse(mouseX, mouseY, 30, 30);
  
  // Croix
  line(mouseX - 20, mouseY, mouseX - 8, mouseY);
  line(mouseX + 8, mouseY, mouseX + 20, mouseY);
  line(mouseX, mouseY - 20, mouseX, mouseY - 8);
  line(mouseX, mouseY + 8, mouseX, mouseY + 20);
  
  // Point central
  fill(#FF6B6B);
  noStroke();
  ellipse(mouseX, mouseY, 4, 4);
}

void mousePressed() {
  if (!gameStarted) {
    gameStarted = true;
    return;
  }
  
  if (gameOver) {
    // Reset
    score = 0;
    missed = 0;
    level = 1;
    targetSpeed = 2;
    targetSize = 50;
    spawnRate = 60;
    targets.clear();
    gameOver = false;
    return;
  }
  
  // Vérifier si une cible est touchée
  for (int i = targets.size() - 1; i >= 0; i--) {
    Target t = targets.get(i);
    if (t.isHit(mouseX, mouseY)) {
      targets.remove(i);
      score++;
      break;
    }
  }
}

// Classe Target
class Target {
  float x, y;
  float size;
  float maxLife;
  float life;
  float speed;
  color col;
  
  Target(float x, float y, float size, float speed) {
    this.x = x;
    this.y = y;
    this.size = size;
    this.speed = speed;
    this.maxLife = 180 - speed * 15;
    this.life = maxLife;
    this.col = levelColors[(int)random(levelColors.length)];
  }
  
  void update() {
    life -= speed;
  }
  
  void display() {
    float alpha = map(life, 0, maxLife, 50, 255);
    float currentSize = map(life, 0, maxLife, size * 0.5, size);
    
    // Ombre
    fill(0, 50);
    noStroke();
    ellipse(x + 3, y + 3, currentSize, currentSize);
    
    // Cible principale
    fill(col, alpha);
    stroke(255, alpha);
    strokeWeight(2);
    ellipse(x, y, currentSize, currentSize);
    
    // Cercle intérieur
    fill(255, alpha * 0.8);
    noStroke();
    ellipse(x, y, currentSize * 0.4, currentSize * 0.4);
    
    // Point central
    fill(col, alpha);
    ellipse(x, y, currentSize * 0.15, currentSize * 0.15);
  }
  
  boolean isHit(float mx, float my) {
    return dist(mx, my, x, y) < size / 2;
  }
  
  boolean isExpired() {
    return life <= 0;
  }
}
