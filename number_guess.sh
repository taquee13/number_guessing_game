#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Check user exists
USER_RESULT=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_RESULT ]]
then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  GAMES_PLAYED=0
  BEST_GAME=null
else
  # Existing user
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_RESULT"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET=$(( RANDOM % 1000 + 1 ))
echo "Guess the secret number between 1 and 1000:"

GUESSES=0

while true
do
  read GUESS

  # Validate integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  ((GUESSES++))

  if (( GUESS < SECRET ))
  then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET ))
  then
    echo "It's lower than that, guess again:"
  else
    break
  fi
done

# Finished
echo "You guessed it in $GUESSES tries. The secret number was $SECRET. Nice job!"

# Update database
UPDATE_GP=$($PSQL "UPDATE users SET games_played=games_played+1 WHERE user_id=$USER_ID")

# Update best game
if [[ $BEST_GAME == " " ]] || [[ -z $BEST_GAME ]] || (( GUESSES < BEST_GAME ))
then
  UPDATE_BG=$($PSQL "UPDATE users SET best_game=$GUESSES WHERE user_id=$USER_ID")
fi

# Insert game record
INSERT_GAME=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $GUESSES)")
