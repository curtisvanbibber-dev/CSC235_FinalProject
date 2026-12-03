#include <Keypad.h>
#include <TM1637Display.h>

const byte rows = 4;
const byte cols = 4;

char keys[rows][cols] = {

  {'1', '2', '3', 'A'},
  {'4', '5', '6', 'B'},
  {'7', '8', '9', 'C'},
  {'*', '0', '#', 'D'}
};

byte rowPins[4] = {9, 8, 7, 6};
byte colPins[4] = {5, 4, 3, 2};

Keypad keypad = Keypad(makeKeymap(keys), rowPins, colPins, rows, cols);

#define CLK A0
#define DIO A1

TM1637Display display(CLK, DIO);

int buzzerPin = 10;

String correctCode = "";
String enteredCode = "";

String receivedMessage = "";

int startingTime = 90;
int timeLeft = 90;

unsigned long previousSecond = 0;

bool codeReceived = false;
bool gameStarted = false;
bool gameOver = false;
bool gameWon = false;

int lastDisplayedTime = -1;

void setup() {

  Serial.begin(9600);
  pinMode(buzzerPin, OUTPUT);
  display.setBrightness(7);
  display.showNumberDecEx(0, 0b01000000, true);
  noTone(buzzerPin);
  Serial.println("READY");
}

void loop() {

  receiveCode();
  checkKeypad();
  updateTimer();
  updateDisplay();
}

void receiveCode() {

  while (Serial.available() > 0) {

    char incoming = Serial.read();
    if (incoming == '\n') {

      receivedMessage.trim();
      if (receivedMessage.startsWith("CODE:")) {

        String newCode = receivedMessage.substring(5);

        if (newCode.length() == 4 && isNumericCode(newCode) && !gameOver && !gameWon) {

          correctCode = newCode;
          codeReceived = true;
          enteredCode = "";
          Serial.println("CODE RECEIVED");
        }
      }
      else if (receivedMessage == "START") {

        if (!gameStarted && !gameOver) {

          startTimer();
        }
      }
      else if (receivedMessage == "RESET") {

        resetGame();
      }
      receivedMessage = "";
    }
    else if (incoming != '\r') {

      receivedMessage += incoming;
    }
  }
}

bool isNumericCode(String code) {

  for (int i = 0; i < code.length(); i++) {

    if (code[i] < '0' || code[i] > '9') {

      return false;
    }
  }
  return true;
}

void startTimer() {

  timeLeft = startingTime;
  previousSecond = millis();
  lastDisplayedTime = -1;
  gameStarted = true;
  gameOver = false;
  gameWon = false;
  enteredCode = "";
  noTone(buzzerPin);
  Serial.println("STARTED");
}

void checkKeypad() {

  char key = keypad.getKey();
  if (key && gameStarted && codeReceived &&
      !gameOver && !gameWon) {

    if (key >= '0' && key <= '9') {

      int position = enteredCode.length();
      if (key != correctCode[position]) {

        failGame("WRONG");
      } else {

        enteredCode += key;
        if (enteredCode.length() == 4) {

          winGame();
        }
      }
    }
  }
}

void winGame() {

  gameWon = true;
  gameOver = true;
  gameStarted = false;
  noTone(buzzerPin);
  display.showNumberDec(1111, true);
  Serial.println("SUCCESS");
}

void failGame(String reason) {

  if (gameOver || gameWon) {

    return;
  }
  gameOver = true;
  gameStarted = false;
  timeLeft = 0;
  display.showNumberDecEx(0, 0b01000000, true);
  tone(buzzerPin, 1000);
  Serial.print("FAIL:");
  Serial.println(reason);
}

void updateTimer() {

  if (gameStarted && !gameOver && !gameWon) {

    if (millis() - previousSecond >= 1000) {

      previousSecond += 1000;
      timeLeft--;
      if (timeLeft <= 0) {

        timeLeft = 0;
        failGame("TIME");
      }
    }
  }
}

void updateDisplay() {

  if (gameStarted && !gameOver && !gameWon) {

    if (timeLeft != lastDisplayedTime) {

      int minutes = timeLeft / 60;
      int seconds = timeLeft % 60;
      int displayTime = minutes * 100 + seconds;
      display.showNumberDecEx(displayTime, 0b01000000, true);
      lastDisplayedTime = timeLeft;
    }
  }
}

void resetGame() {

  noTone(buzzerPin);
  correctCode = "";
  enteredCode = "";
  receivedMessage = "";
  timeLeft = startingTime;
  codeReceived = false;
  gameStarted = false;
  gameOver = false;
  gameWon = false;
  lastDisplayedTime = -1;
  display.showNumberDecEx(0, 0b01000000, true);
  Serial.println("RESET COMPLETE");
}