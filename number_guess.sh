#!/bin/bash
# number_guess.sh - freeCodeCamp Number Guessing Game

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# 1) Username (mensaje exacto)
echo "Enter your username:"
read USERNAME

# Limitar a 22 chars para evitar error en VARCHAR(22)
if (( ${#USERNAME} > 22 )); then
  USERNAME="${USERNAME:0:22}"
fi

# 2) Consultar/crear usuario
USER_ID="$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")"

if [[ -z "$USER_ID" ]]; then
  # Usuario nuevo
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME');" > /dev/null
  USER_ID="$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")"
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Usuario existente
  GAMES_PLAYED="$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID;")"
  BEST_GAME="$($PSQL "SELECT COALESCE(MIN(guesses), 0) FROM games WHERE user_id=$USER_ID;")"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# 3) Número secreto 1–1000
SECRET=$(( RANDOM % 1000 + 1 ))

# 4) Primer prompt de guess (mensaje exacto)
echo "Guess the secret number between 1 and 1000:"

ATTEMPTS=0
while true; do
  read GUESS

  # Validar entero
  if ! [[ "$GUESS" =~ ^-?[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  ATTEMPTS=$((ATTEMPTS + 1))

  if (( GUESS < SECRET )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET )); then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $ATTEMPTS tries. The secret number was $SECRET. Nice job!"
    $PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $ATTEMPTS);" > /dev/null
    break
  fi
done

