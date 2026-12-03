import processing.serial.*;

Player player;

int city = 0;
PImage centerCity;
PImage centerLeftCity;
PImage centerRightCity;
PImage topCity;
PImage topRightCity;
PImage topLeftCity;
PImage bottomCity;
PImage bottomLeftCity;
PImage bottomRightCity;

PImage steve;
PImage homeless;
PImage math;
PImage plumber;

NPC[] npcs = new NPC[4];

int activeNPC = -1;
boolean challengeStarted = false;
boolean resultShown = false;
String playerAnswer = "";
String feedback = "";
int memoryStart = 0;

String[] collectedDigits = {"?", "?", "?", "?"};
int collectedCount = 0;
String secretCode = "";

int startingTime = 90;
int timeLeft = 90;
int previousSecond = 0;
boolean timerRunning = false;
boolean timerExpired = false;
boolean gameStarted = false;

Serial arduino;
int arduinoPort = 5;
boolean gameFailed = false;
boolean gameWon = false;
String failureMessage = "";
boolean arduinoCodeReady = false;
boolean startCommandSent = false;

void setup() {

  size(1000, 700);

  player = new Player(300, 300);

  centerCity = loadImage("center.png");
  centerRightCity = loadImage("centerRight.png");
  centerLeftCity = loadImage("centerLeft.png");
  topCity = loadImage("top.png");
  topLeftCity = loadImage("topleft.jpg");
  topRightCity = loadImage("topRight.jpg");
  bottomCity = loadImage("bottom.png");
  bottomLeftCity = loadImage("bottomLeft.png");
  bottomRightCity = loadImage("bottomRight.jpg");
  
  homeless = loadImage("homeless.png");
  math = loadImage("math.png");
  plumber = loadImage("plumber.png");
  steve = loadImage("steve.png");

  npcs[0] = new NPC(5, 500, 330, "Math Teacher", math);
  npcs[1] = new NPC(6, 500, 330, "Homeless Man", homeless);
  npcs[2] = new NPC(7, 500, 330, "Steve", steve);
  npcs[3] = new NPC(8, 500, 330, "Plumber", plumber);
  
  secretCode = str(int(random(0, 10))) +
             str(int(random(0, 10))) +
             str(int(random(0, 10))) +
             str(int(random(0, 10)));
  arduino = new Serial(this, "COM5", 9600);
  arduino.bufferUntil('\n');
}

void draw() {

  if (!gameStarted) {

    drawStartScreen();
    return;
  }
  drawCity();
  if (activeNPC == -1 && !timerExpired && !gameWon) {

    player.move();
    changeArea();
  }
  drawNPCs();
  player.render();
  checkNPCDistance();
  updateTimer();
  drawHUD();
  if (activeNPC != -1 && !timerExpired && !gameWon) {

    drawNPCWindow();
  }

  if (timerExpired) {

    drawTimeExpired();
  } else if (gameWon) {

    drawGameWon();
  }
}

void drawCity() {

  if (city == 0) {

    image(centerCity, 0, 0, width, height);
  }
  if (city == 1) {

    image(topCity, 0, 0, width, height);
  }
  if (city == 2) {

    image(bottomCity, 0, 0, width, height);
  }
  if (city == 3) {

    image(centerLeftCity, 0, 0, width, height);
  }
  if (city == 4) {

    image(centerRightCity, 0, 0, width, height);
  }
  if (city == 5) {

    image(topLeftCity, 0, 0, width, height);
  }
  if (city == 6) {

    image(topRightCity, 0, 0, width, height);
  }
  if (city == 7) {

    image(bottomLeftCity, 0, 0, width, height);
  }
  if (city == 8) {

    image(bottomRightCity, 0, 0, width, height);
  }
}

void changeArea() {

  if (city == 0) {

    if (player.y < 0) {

      city = 1;
      player.y = height - 55;
    } else if (player.y > height - 55) {

      city = 2;
      player.y = 0;
    } else if (player.x < 0) {

      city = 3;
      player.x = width - 40;
    } else if (player.x > width - 40) {

      city = 4;
      player.x = 0;
    }
  } else if (city == 1) {

    if (player.y > height) {

      city = 0;
      player.y = 0;
    } else if (player.x < 0) {

      city = 5;
      player.x = width - 40;
    } else if (player.x > width - 40) {

      city = 6;
      player.x = 0;
    } else if (player.y < 0) {

      player.y = 0;
    }
  } else if (city == 2) {
    
    if (player.y < 0) {

      city = 0;
      player.y = height - 55;
    } else if (player.x < 0) {

      city = 7;
      player.x = width - 40;
    } else if (player.x > width - 40) {

      city = 8;
      player.x = 0;
    } else if (player.y > height - 55) {
      
      player.y = height - 55;
    }
  } else if (city == 3) {
    
    if (player.x > width) {
      
      city = 0;
      player.x = 0;
    } else if (player.y < 0) {
      
      city = 5;
      player.y = height - 55;
    } else if (player.y > height - 55) {
      
      city = 7;
      player.y = 0;
    } else if (player.x < 0) {
      
      player.x = 0;
    }
  } else if (city == 4) {
    
    if (player.x < 0) {
      
      city = 0;
      player.x = width - 40;
    } else if (player.y < 0) {
      
      city = 6;
      player.y = height - 55;
    } else if (player.y > height - 55) {
      
      city = 8;
      player.y = 0;
    } else if (player.x > width - 40) {
      
      player.x = width - 40;
    }
  } else if (city == 5) {
    
    if (player.x > width - 40) {
      
      city = 1;
      player.x = 0;
    } else if (player.y > height - 55) {
      
      city = 3;
      player.y = 0;
    }
    if (player.x < 0) {
      
      player.x = 0;
    }
    if (player.y < 0) {
      
      player.y = 0;
    }
  } else if (city == 6) {
    
    if (player.x < 0) {
      
      city = 1;
      player.x = width - 40;
    } else if (player.y > height - 55) {
      
      city = 4;
      player.y = 0;
    }
    if (player.x > width - 40) {
      
      player.x = width - 40;
    }
    if (player.y < 0) {
      
      player.y = 0;
    }
  } else if (city == 7) {
    
    if (player.x > width - 40) {
      
      city = 2;
      player.x = 0;
    } else if (player.y < 0) {
      
      city = 3;
      player.y = height - 55;
    }
    if (player.x < 0) {
      
      player.x = 0;
    }
    if (player.y > height - 55) {
      
      player.y = height - 55;
    }
  } else if (city == 8) {
    
    if (player.x < 0) {
      
      city = 2;
      player.x = width - 40;
    } else if (player.y < 0) {
      
      city = 4;
      player.y = height - 55;
    }
    if (player.x > width - 40) {
      
      player.x = width - 40;
    }
    if (player.y > height - 55) {
      
      player.y = height - 55;
    }
  }
}

void drawNPCs() {
  
  for (int i = 0; i < npcs.length; i++) {
    
    if (npcs[i].city == city) {
      
      npcs[i].render();
    }
  }
}

void checkNPCDistance() {
  
  if (activeNPC == -1 && !timerExpired && !gameWon) {
    
    for (int i = 0; i < npcs.length; i++) {
      
      if (npcs[i].city == city && !npcs[i].completed) {
        
        float playerCenterX = player.x + 20;
        float playerCenterY = player.y + 27;
        if (dist(playerCenterX, playerCenterY, npcs[i].x, npcs[i].y) < 85) {
          
          fill(0, 190);
          rect(npcs[i].x - 85, npcs[i].y - 85, 170, 28, 6);
          fill(255);
          textAlign(CENTER);
          text("Press E to talk", npcs[i].x, npcs[i].y - 66);
        }
      }
    }
  }
}

void openNearbyNPC() {
  
  for (int i = 0; i < npcs.length; i++) {
    
    if (npcs[i].city == city) {
      
      float playerCenterX = player.x + 20;
      float playerCenterY = player.y + 27;
      if (dist(playerCenterX, playerCenterY, npcs[i].x, npcs[i].y) < 85) {
        
        activeNPC = i;
        challengeStarted = false;
        resultShown = false;
        playerAnswer = "";
        if (npcs[i].completed) {
          
          feedback = "You already completed my challenge! Press E to close.";
          resultShown = true;
        } else {
          
          feedback = "Press E to begin my challenge.";
        }
        stopPlayer();
        return;
      }
    }
  }
}

void startChallenge() {
  
  challengeStarted = true;
  resultShown = false;
  playerAnswer = "";
  feedback = "";
  if (activeNPC == 1) {
    
    memoryStart = millis();
  }
}

void submitAnswer() {
  
  String correctAnswer = "";
  if (activeNPC == 0) {
    
    correctAnswer = "8";
  } else if (activeNPC == 1) {
    
    correctAnswer = "274";
  } else if (activeNPC == 2) {
    
    correctAnswer = "12";
  } else if (activeNPC == 3) {
    
    correctAnswer = "6";
  }
  if (playerAnswer.equals(correctAnswer)) {
    
    collectedDigits[activeNPC] = secretCode.substring(activeNPC, activeNPC + 1);
    npcs[activeNPC].completed = true;
    collectedCount++;
    resultShown = true;
    feedback = "Correct! You earned the digit " + secretCode.substring(activeNPC, activeNPC + 1) + ". Press E to close.";
  } else {
    
    playerAnswer = "";
    feedback = "That is not correct. Try again!";
    if (activeNPC == 1) {
      
      memoryStart = millis();
    }
  }
}

void startGame() {

  gameStarted = true;
  timeLeft = startingTime;
  previousSecond = millis();
  timerRunning = true;
  timerExpired = false;
  gameFailed = false;
  gameWon = false;
  failureMessage = "";
  activeNPC = -1;
  startCommandSent = false;
  if (arduinoCodeReady) {

    arduino.write("START\n");
    startCommandSent = true;
  }
  stopPlayer();
}

void drawStartScreen() {
  
  background(15, 20, 30);

  fill(230, 175, 75);
  textAlign(CENTER);
  textSize(46);
  text("THE SECRET CODE", width / 2, height / 2 - 105);

  fill(255);
  textSize(21);
  text("Find all four npcs and complete their challenges.", width / 2, height / 2 - 35);
  text("Collect four digits before the timer reaches zero.", width / 2, height / 2 + 5);

  fill(255, 220, 120);
  textSize(25);
  text("90 SECONDS", width / 2, height / 2 + 75);

  fill(255);
  textSize(18);
  text("Press SPACE to start", width / 2, height / 2 + 145);
}

void updateTimer() {
  
  if (timerRunning && !timerExpired && !gameWon) {
    
    if (millis() - previousSecond >= 1000) {
      
      previousSecond = previousSecond + 1000;
      timeLeft--;
      if (timeLeft <= 0) {
        
        timeLeft = 0;
        timerRunning = false;
        timerExpired = true;
        failureMessage = "TIME IS UP!";
        stopPlayer();
      }
    }
  }
}

void drawHUD() {
  
  noStroke();
  fill(0, 190);
  rect(15, 15, 190, 62, 10);
  fill(255);
  textAlign(LEFT);
  textSize(14);
  text("TIME", 30, 38);
  textSize(25);
  if (timerRunning || timerExpired) {
    
    int minutes = timeLeft / 60;
    int seconds = timeLeft % 60;
    String timeText = nf(minutes, 2) + ":" + nf(seconds, 2);
    if (timeLeft <= 15) {
      
      fill(255, 75, 75);
    }
    text(timeText, 30, 66);
  } else {
    
    text("--:--", 30, 66);
  }
  fill(0, 190);
  rect(width - 255, 15, 240, 62, 10);
  fill(255);
  textAlign(LEFT);
  textSize(14);
  text("SECRET CODE", width - 240, 38);
  textSize(25);
  text(collectedDigits[0] + "  " + collectedDigits[1] + "  " + collectedDigits[2] + "  " + collectedDigits[3], width - 240, 66);
}

void drawNPCWindow() {
  
  fill(0, 225);
  rect(110, height - 205, width - 220, 175, 12);
  fill(255);
  textAlign(LEFT);
  textSize(21);
  text(npcs[activeNPC].name, 135, height - 170);
  textSize(16);
  if (!challengeStarted && !resultShown) {
    
    text(npcIntroduction(), 135, height - 135, width - 270, 60);
    text("Press E to start | ESC to leave", 135, height - 55);
  } else if (resultShown) {
    
    text(feedback, 135, height - 125, width - 270, 60);
  } else {
    
    text(miniGameQuestion(), 135, height - 135, width - 270, 55);
    if (activeNPC == 1 && millis() - memoryStart < 2500) {
      
      textAlign(CENTER);
      textSize(32);
      text("2  7  4", width / 2, height - 75);
      textSize(14);
      text("Remember this sequence!", width / 2, height - 48);
    } else {
      
      textAlign(LEFT);
      text("Your answer: " + playerAnswer + "_", 135, height - 85);
      text("Type your answer and press ENTER. Press BACKSPACE to erase.", 135, height - 55);
    }
    if (feedback.length() > 0) {
      
      fill(255, 210, 100);
      text(feedback, 570, height - 85);
    }
  }
}

String npcIntroduction() {
  
  if (activeNPC == 0) {
    
    return "I have a number pattern with one missing number. Find the number that belongs in the blank.";
  } else if (activeNPC == 1) {
    
    return "I will show you a short sequence. Memorize it and type it back after it disappears.";
  } else if (activeNPC == 2) {
    
    return "Solve my math problem to earn a digit for the secret code.";
  } else {
    
    return "Use my clue to figure out the hidden number. It will earn you another code digit.";
  }
}

String miniGameQuestion() {
  
  if (activeNPC == 0) {
    
    return "PATTERN:  2, 4, 6, __, 10. What number is missing?";
  } else if (activeNPC == 1) {
    
    return "MEMORY: Type the three-digit sequence you just saw.";
  } else if (activeNPC == 2) {
    
    return "MATH: What is 7 + 5?";
  } else {
    
    return "CODE BREAKER: I am an even number greater than 4 and less than 8. What am I?";
  }
}

void drawTimeExpired() {
  
  fill(0, 210);
  rect(0, 0, width, height);
  fill(255, 70, 70);
  textAlign(CENTER);
  textSize(42);
  text("GAME OVER!", width / 2, height / 2 - 35);
  fill(255);
  textSize(19);
  text(failureMessage, width / 2, height / 2 + 10);
  text("The secret code was " + secretCode, width / 2, height / 2 + 45);
}

void drawGameWon() {
  
  fill(0, 220);
  rect(0, 0, width, height);
  fill(100, 230, 130);
  textAlign(CENTER);
  textSize(42);
  text("YOU WON!", width / 2, height / 2 - 35);
  fill(255);
  textSize(20);
  text("You successfully unlocked the secret code!", width / 2, height / 2 + 15);
  text("Secret Code: " + secretCode, width / 2, height / 2 + 55);
}

void serialEvent(Serial port) {

  String message = port.readStringUntil('\n');
  if (message != null) {

    message = trim(message);
    println("Arduino: " + message);
    if (message.equals("READY")) {

      arduino.write("CODE:" + secretCode + "\n");
      println("Secret code sent: " + secretCode);
    } else if (message.equals("CODE RECEIVED")) {

      arduinoCodeReady = true;
      println("Arduino received secret code!");
      if (gameStarted && !startCommandSent) {

        arduino.write("START\n");
        startCommandSent = true;
      }
    } else if (message.equals("SUCCESS")) {

      gameWon = true;
      timerRunning = false;
      stopPlayer();
    } else if (message.equals("FAIL:WRONG")) {

      gameFailed = true;
      timerExpired = true;
      timerRunning = false;
      failureMessage = "INCORRECT SECRET CODE!";
      stopPlayer();
    } else if (message.equals("FAIL:TIME")) {

      gameFailed = true;
      timerExpired = true;
      timerRunning = false;
      failureMessage = "TIME IS UP!";
      stopPlayer();
    }
  }
}

void stopPlayer() {
  
  player.up = false;
  player.down = false;
  player.left = false;
  player.right = false;
}

void keyPressed() {
  
  if (!gameStarted) {
    
    if (key == ' ') {
      
      startGame();
    }
    return;
  }
  if (timerExpired || gameWon) {
    
    return;
  }
  if (activeNPC != -1) {
    
    if (key == ESC) {
      
      key = 0;
      activeNPC = -1;
      challengeStarted = false;
      resultShown = false;
      return;
    }
    if (key == 'e' || key == 'E') {
      
      if (!challengeStarted && !resultShown) {
        
        startChallenge();
      } else if (resultShown) {
        
        activeNPC = -1;
        challengeStarted = false;
        resultShown = false;
      }
      return;
    }
    if (challengeStarted && !resultShown) {
      
      if (activeNPC == 1 && millis() - memoryStart < 2500) {
        
        return;
      }
      if (key == BACKSPACE) {
        
        if (playerAnswer.length() > 0) {
          
          playerAnswer = playerAnswer.substring(0, playerAnswer.length() - 1);
        }
      } else if (key == ENTER || key == RETURN) {

        submitAnswer();
      } else if (key >= '0' && key <= '9' && playerAnswer.length() < 4) {

        playerAnswer = playerAnswer + key;
      }
    }
    return;
  }
  if (key == 'e' || key == 'E') {

    openNearbyNPC();
  }
  if (key == 'w' || keyCode == UP) {

    player.up = true;
  }
  if (key == 's' || keyCode == DOWN) {

    player.down = true;
  }
  if (key == 'a' || keyCode == LEFT) {

    player.left = true;
  }
  if (key == 'd' || keyCode == RIGHT) {

    player.right = true;
  }
}

void keyReleased() {

  if (key == 'w' || keyCode == UP) {

    player.up = false;
  }
  if (key == 's' || keyCode == DOWN) {

    player.down = false;
  }
  if (key == 'a' || keyCode == LEFT) {

    player.left = false;
  }
  if (key == 'd' || keyCode == RIGHT) {

    player.right = false;
  }
}
