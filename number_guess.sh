#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --quiet --no-align -c"

echo Enter your username:
read USERNAME

IFS="|" read ID DB_USERNAME PLAYED BEST <<< "$($PSQL "select * from users where username = '$USERNAME'")" 

if [[ -z $DB_USERNAME ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  ($PSQL "insert into users(username) values('$USERNAME')")
else
  echo "Welcome back, $USERNAME! You have played $PLAYED games, and your best game took $BEST guesses."
fi

echo Guess the secret number between 1 and 1000:

read GUESS

NUMBER=$RANDOM%1000
GUESSES=1

GUESS_NUMBER() {
  if (( $1 == NUMBER ))
  then
    ($PSQL "UPDATE users set games_played = games_played + 1 where username = '$USERNAME'")
    if [[ ! -z $BEST ]]
    then
      if (( GUESSES < BEST  ))
      then
        ($PSQL "UPDATE users set best_game = $GUESSES where username = '$USERNAME'")
      fi
    else
      ($PSQL "UPDATE users set best_game = $GUESSES where username = '$USERNAME'")
    fi
    echo "You guessed it in $GUESSES tries. The secret number was $1. Nice job!"
  elif [[ ! $1 =~ [0-9]+ ]]
  then
    echo "That is not an integer, guess again:"
    (( GUESSES++ ))
    read GUESS
    GUESS_NUMBER $GUESS
  elif (( $1 > NUMBER ))
  then
    echo "It's lower than that, guess again:"
    (( GUESSES++ ))
    read GUESS
    GUESS_NUMBER $GUESS
  else 
    echo "It's higher than that, guess again:"
    (( GUESSES++ ))
    read GUESS
    GUESS_NUMBER $GUESS
  fi
}

GUESS_NUMBER $GUESS