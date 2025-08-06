#!/bin/bash

# Configuración de la conexión a la base de datos
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generar el número secreto entre 1 y 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Pedir el nombre de usuario
echo "Enter your username:"
read USERNAME

# --- VERIFICACIÓN DEL USUARIO ---

# Buscar el usuario en la base de datos
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

# Si el usuario no se encuentra (es nuevo)
if [[ -z $USER_ID ]]
then
  # Mensaje de bienvenida para nuevos usuarios
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  
  # Insertar el nuevo usuario en la base de datos
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  
  # Obtener el nuevo user_id del usuario que acabamos de insertar
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  # Si el usuario ya existe, obtener sus estadísticas
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
  
  # Mensaje de bienvenida para usuarios existentes
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# --- BUCLE PRINCIPAL DEL JUEGO ---

echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

while true
do
  read GUESS
  ((NUMBER_OF_GUESSES++))

  # Verificar si la entrada es un número entero
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  
  # Verificar si el número es correcto
  elif [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    # Guardar la partida en la base de datos
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)")
    
    # Mensaje final
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # Terminar el bucle y el script
    break;
  
  # Verificar si el número es más bajo que el secreto
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  
  # Si el número es más alto que el secreto
  else
    echo "It's lower than that, guess again:"
  fi
done