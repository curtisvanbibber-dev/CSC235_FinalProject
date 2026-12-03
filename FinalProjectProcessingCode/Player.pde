class Player {

  int x;
  int y;
  int speed = 7;
  PImage spriteSheet;
  PImage detectiveDown;
  PImage detectiveUp;
  PImage detectiveLeft;
  PImage detectiveRight;
  PImage detective;
  boolean up = false;
  boolean down = false;
  boolean left = false;
  boolean right = false;

  Player(int startX, int startY) {

    x = startX;
    y = startY;

    spriteSheet = loadImage("detective.png");

    detectiveDown = spriteSheet.get(350, 25, 350, 450);
    detectiveUp = spriteSheet.get(875, 25, 350, 450);
    detectiveLeft = spriteSheet.get(380, 535, 350, 450);
    detectiveRight = spriteSheet.get(875, 535, 350, 450);
    detective = detectiveDown;
  }


  void move() {

    if(up) {
      
      y = y - speed;
      detective = detectiveUp;
    }

    if(down) {
      
      y = y + speed;
      detective = detectiveDown;
    }

    if(left) {
      
      x = x - speed;
      detective = detectiveLeft;
    }

    if(right) {
      
      x = x + speed;
      detective = detectiveRight;
    }
  }

  void render() {

    image(detective, x, y, 40, 55);
  }
}
