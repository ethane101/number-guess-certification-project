#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RANDOM_NUMBER=$(($RANDOM%1000 + 1))

# user logs in
echo "Enter your username:"
read USERNAME

# check if user exists, if not then create account

GAMES_PLAYED="$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME';")"
BEST_GAME="$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME';")"

if [[ -z $GAMES_PLAYED ]]
then
  # does not exist in database
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # add to database
  ADD_TO_DATABASE="$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0);")"
else
  # exists in database
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

GUESS=""

echo "Guess the secret number between 1 and 1000:"

while [[ $GUESS -ne $RANDOM_NUMBER ]]
do
  GUESS=$(($GUESS+1))
  ((NUM_GUESSES++))
  read GUESS

  if (( $GUESS ))
  then
    # say if it's lower or higher
    if [[ $GUESS -lt $RANDOM_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    elif [[ $GUESS -gt $RANDOM_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
    else
      # the guess is correct!
      echo "You guessed it in $NUM_GUESSES tries. The secret number was $RANDOM_NUMBER. Nice job!"
    fi
  else
    # GUESS is not a valid number
    echo "That is not an integer, guess again:"
  fi
done

# update database with game progress:
# increment games_played, change best_game if necessary
INCREMENT_GAMES="$($PSQL "UPDATE users SET games_played=games_played+1 WHERE username='$USERNAME';")"

if [[ $NUM_GUESSES -lt $BEST_GAME ]]
then
  UPDATE_BEST="$($PSQL "UPDATE users SET best_game=$NUM_GUESSES WHERE username='$USERNAME';")"
fi

# update if first time playing
if [[ -z $BEST_GAME ]]
then
  UPDATE_BEST="$($PSQL "UPDATE users SET best_game=$NUM_GUESSES WHERE username='$USERNAME';")"
fi