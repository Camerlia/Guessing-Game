#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read username

USER_EXISTS=$($PSQL "SELECT user_id FROM users WHERE username='$username'")

if [[ -z $USER_EXISTS ]]
then
    INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$username')")
    echo "Welcome, $username! It looks like this is your first time here."
    USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$username'")
else
    USER_ID=$USER_EXISTS
    GAMES_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE user_id=$USER_ID")
    BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
    
    if [[ -z "$BEST_GAME" ]]
    then
        BEST_GAME=0
    fi
    
    echo "Welcome back, $username! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"

while true
do
    read GUESS
    ((GUESS_COUNT++))
    
    if [[ ! $GUESS =~ ^[0-9]+$ ]]
    then
        echo "That is not an integer, guess again:"
        ((GUESS_COUNT--))
        continue
    fi
    
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
        echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
        
        INSERT_GAME=$($PSQL "INSERT INTO games(user_id, guesses, secret_number) VALUES($USER_ID, $GUESS_COUNT, $SECRET_NUMBER)")
        break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
        echo "It's lower than that, guess again:"
    else
        echo "It's higher than that, guess again:"
    fi
done
