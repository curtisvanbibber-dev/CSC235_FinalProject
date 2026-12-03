class NPC {

  int city;
  int x;
  int y;
  String name;
  PImage sprite;
  boolean completed = false;

  NPC(int npcCity, int npcX, int npcY, String npcName, PImage npcSprite) {
    
    city = npcCity;
    x = npcX;
    y = npcY;
    name = npcName;
    sprite = npcSprite;
  }

  void render() {
    
    imageMode(CORNER);
    image(sprite, x - 35, y - 75, 70, 90);
    noStroke();
    fill(255);
    textAlign(CENTER);
    textSize(12);
    text(name, x, y + 43);

    if (completed) {
      
      fill(80, 220, 100);
      text("Completed", x, y + 58);
    }
  }
}
