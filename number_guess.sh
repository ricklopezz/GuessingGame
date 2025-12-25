
#!/bin/bash
# number_guess.sh - freeCodeCamp Number Guessing Game

# PSQL helper
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# 1) Solicitar username (exacto mensaje)
echo "Enter your username:"
read USERNAME

#if [ ${#USERNAME} -gt 22 ]; then 
#  USERNAME="${USERNAME:0:22}"; 
#fi

# Normalizar: trim espacios (bash ya lo lee simple; opcional)
# Validar longitud (hasta 22 caracteres) – la DB lo controla con VARCHAR(22).
# Si excede, se truncaría al insertar. Para usuario: asumimos válido.

# 2) Consultar si existe el usuario
USER_ROW="$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")"

if [[ -z "$USER_ROW" ]]; then
  # No existe: insertarlo y mensaje de bienvenida nuevo
  INSERT_USER="$($PSQL "INSERT INTO users(username) VALUES('$USERNAME');")"
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Recuperar user_id
  USER_ID="$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")"
else
  # Existe
  USER_ID="$USER_ROW"
  # games_played = total de partidas
  GAMES_PLAYED="$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID;")"
  # best_game = mínimo guesses (si no ha jugado, COUNT será 0; maneja eso)
  BEST_GAME="$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID;")"
  if [[ -z "$GAMES_PLAYED" || "$GAMES_PLAYED" == "0" ]]; then
    echo "Welcome back, $USERNAME! You have played 0 games, and your best game took 0 guesses."
  else
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
fi

# 3) Generar número secreto entre 1 y 1000
SECRET=$(( RANDOM % 1000 + 1 ))

# 4) Empezar a pedir guesses (exacto mensaje)
echo "Guess the secret number between 1 and 1000:"

ATTEMPTS=0

while true; do
  read GUESS

  # Validar entero
  if ! [[ "$GUESS" =~ ^-?[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  # Contar intento
  ATTEMPTS=$((ATTEMPTS + 1))

  # Comparar
  if (( GUESS < SECRET )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET )); then
    echo "It's lower than that, guess again:"
  else
    # Adivinó
    echo "You guessed it in $ATTEMPTS tries. The secret number was $SECRET. Nice job!"
    # Registrar juego en DB
    INSERT_GAME="$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $ATTEMPTS);")"
    break
  fi
done
