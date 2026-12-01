Original App Design Project - README Template
===

# SumFlip

## Table of Contents

1. [Overview](#Overview)
2. [Product Spec](#Product-Spec)
3. [Wireframes](#Wireframes)
4. [Schema](#Schema)

## Overview

1. [Go to Units 8](#Unit8)
2. [Go to Units 9](#Unit9)
3. [Go to Units 10](#Unit10)

### Description

SumFlip is an interactive math card game designed to make practicing math fun, challenging, and competitive. The game displays a target number, and players must flip two hidden number cards to find a combination that produces the target using addition, subtraction, multiplication, or division.

For example, if the target number is 5 and the selected operation is addition, players must find two cards containing numbers that add up to 5, such as 2 and 3.

Players earn points for correct matches and try to achieve the highest score before the timer runs out. The app will also include different difficulty levels to make the game accessible to beginners and more experienced players.

We plan to include leaderboards, multiplayer challenges, sound effects, and card-flipping animations to make the experience more engaging.

### App Evaluation

[Evaluation of your app across the following attributes]
- **Category:** Education, Games, Entertainment
- **Mobile:** IOS Application only
- **Story:**  SumFlip turns basic math practice into an entertaining game. Instead of solving traditional math questions, players use memory and problem-solving skills to find number combinations while competing against time. The goal is to make learning and practicing math enjoyable.
- **Market:** The app is designed for everyone.
- **Habit:** SumFlip is designed for both daily and occasional use.
- **Scope:** The core app will focus on card-flipping gameplay, mathematical operations, difficulty levels, a countdown timer, and score tracking.

## Product Spec

### 1. User Stories (Required and Optional)

**Required Must-have Stories**

* User can start a new game from the home screen
* User can select a mathematical operation (addition, subtraction, multiplication, or division)
* User can choose a difficulty level (Easy, Medium, or Hard)
* User can see a randomly generated target number
* User can tap cards to flip them and reveal hidden numbers
* User can select two cards to try to produce the target number

**Optional Nice-to-have Stories**

* User can view a leaderboard displaying the highest scores
* User can pause and resume a game
* User can compete against another player in multiplayer mode

### 2. Screen Archetypes

- [ ] **Home Screen**
* User can tap the Play button to start setting up a game
* User can see the SumFlip app name and game logo
- [ ] **Game Setup Screen**
* User can select a mathematical operation
* User can choose between Easy, Medium, and Hard difficulty
- [ ] **Game Screen**
* User can see the target number displayed at the top
* User can tap hidden cards to reveal their numbers
* User can select two cards to find a correct mathematical combination
- [ ] **Game Results Screen**
* User can view their final score
* User can choose to play again

### 3. Navigation

SumFlip will primarily use flow-based navigation because players move through a game from setup to gameplay and results.


**Flow Navigation** (Screen to Screen)

- [ ] **Home Screen**
  * Leads to **Game Setup Screen** when user press play
- [ ] **Game Setup Screen**
  * Leads to **Game Screen** when the user selects an operation and difficulty level and taps Start Game
  * Leads back to **Home Screen** when the user selects Back
- [ ] **Game Screen**
  * Leads to **Game Results** Screen when the timer reaches zero
- [ ] **Game Results Screen**
  * Leads to **Game Screen** when the user selects Play Again, using the previously selected settings
  * Leads to **Home Screen** when the user selects Home.

## Wireframes

[Handwritten.pdf](https://github.com/user-attachments/files/34383141/Handwritten.pdf)


### [BONUS] Digital Wireframes & Mockups

<img width="1536" height="426" alt="sumflip-digital" src="https://github.com/user-attachments/assets/3762999f-a365-4663-8490-0274192016da" />


### [BONUS] Interactive Prototype

## Schema 


### Models

The following models represent the data we plan to use for SumFlip. The final structure may change during development.

| Property | Type   | Description                                  |
|----------|--------|----------------------------------------------|
| username | String | Player's display name|
| score    | Int    | Player's score       |



### Networking

The core SumFlip game can run locally without requiring an external API. Game logic, card generation, scoring, and the countdown timer will be handled directly within the application.

If we implement an online leaderboard or multiplayer functionality, we may use a backend service such as Firebase to store and retrieve player information.

### Potential Network Requests

#### Leaderboard Screen

Retrieve top player scores from the database.

Retrieve a player's ranking and personal best score.

### Game Results Screen

Save a completed game's score to the database.

Update the player's high score if a new record is achieved.

### Possible Firebase Operations (Optional)

Read documents from a leaderboard collection to display high scores.

Create a document in the scores collection when a game finishes.

Update a player's high-score document.

Create and update documents in a matches collection for multiplayer games.


These are proposed database operations rather than finalized API endpoints. The exact networking implementation will be determined during development.




## Unit8

### Unit 8: Group Milestone 2 — Sprint 1 Progress Sprint 1 Goal

Our goal for Sprint 1 was to create the foundation of SumFlip using SwiftUI. We focused on building the main screens, setting up navigation, and creating basic card interactions before implementing the full game logic.

### Features Implemented

During Sprint 1, we completed the following:

- Created the initial SumFlip iOS project using SwiftUI.
- Developed the Home Screen with a Play button.
- Created the Game Setup Screen with four mathematical operations: addition, subtraction, multiplication, and division.
- Added three difficulty options: Easy, Medium, and Hard.
- Built the Game Screen with a target number, score display, timer display, and number card grid.
- Implemented basic card-flipping interactions that reveal numbers when tapped.
- Created a Game Results Screen that displays a placeholder score.
- Added navigation between the main screens.

### Next Steps — Sprint 2

For our next sprint, we plan to:

- Generate random target numbers based on the selected operation.
- Implement logic to check whether two selected cards produce the correct target.
- Add feedback for correct and incorrect matches.
- Implement a working countdown timer.
- Create a scoring system that awards points for correct matches.
- Connect the final score to the Game Results Screen.
- Improve difficulty levels and overall gameplay.

### Sprint 1 Demo

The following video demonstrates our progress during Sprint 1, including navigation between screens, selecting game settings, and flipping cards.

(**Demo Video:**)[https://youtube.com/shorts/PE9hHMcp3Ds?feature=share]

### GitHub Project Board

Our team uses a GitHub Project Board to organize tasks, assign responsibilities, and track development progress.

**Project Board:** [https://github.com/orgs/Codepath-G12Project/projects/1]



## Unit9


### Unit 9: Group Milestone 3 — Sprint 2 Progress

#### Sprint 2 Goal

Our goal for Sprint 2 was to transition from basic
screen navigation and card interactions to a fully
functional core gameplay experience.

#### Features Implemented

- Implemented random target number generation based
  on the selected mathematical operation.
- Added mathematical validation for selected cards.
- Implemented correct and incorrect answer feedback.
- Developed a scoring system that awards 10 points
  per correct match.
- Implemented a functional 60-second countdown timer
  with a progress bar.
- Added tracking for correct matches and total attempts.
- Connected gameplay statistics to the results screen.
- Implemented game reset and replay functionality.
- Added Firebase package dependencies.

#### Sprint 2 Demo

[Build Progress Video](INSERT_VIDEO_LINK)

#### Demo Day Preparation

[Demo Day Practice Video](INSERT_VIDEO_LINK)

#### Next Steps — Sprint 3

- Continue backend integration.
- Test gameplay and resolve remaining bugs.
- Finalize the application and Demo Day presentation.

#### GitHub Project Board

[Project Board](https://github.com/orgs/Codepath-G12Project/projects/1)



## Unit10

### Unit 10: Demo Day Week — Final Sprint

#### Sprint 3 Goal

Our goal for the final sprint is to finalize SumFlip,
complete any remaining improvements, and prepare
for our Demo Day presentation.

#### Demo Day Preparation

- Review the application's core functionality.
- Prepare team introductions and the app pitch.
- Organize a live demonstration of the gameplay.
- Discuss future improvements and additional features.

#### App Pitch

SumFlip makes practicing math fun and interactive
by combining mathematical problem-solving with
memory-based card gameplay. Players race against
the clock to find correct number combinations,
earn points, and challenge themselves across
different difficulty levels.

#### Final Demo

Demo Day: December 1, 2026

[Final Demo Video](INSERT_VIDEO_LINK)

#### Future Improvements

- Online leaderboard and high-score tracking.
- Multiplayer challenges.
- Pause and resume functionality.
- Additional sound effects and animations.

#### Project Reflection

Throughout this project, our team gained experience
with SwiftUI, game development, state management,
Firebase dependencies, and collaborative development
using GitHub. We transformed our original concept
into an interactive math card game designed to make
learning more engaging and enjoyable.
