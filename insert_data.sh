#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
INSERT_TEAM_DATA(){
 cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
 do
  if [[ $WINNER != 'winner' ]]
  then
    # Get team_id
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    # If not found
    if [[ -z $TEAM_ID ]]
    then
      # Insert team into teams
      INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      if [[ $INSERT_TEAM_RESULT == "INSERT 0 1" ]]
      then
        echo "Inserted $WINNER into teams."
      fi
    fi
  fi

  if [[ $OPPONENT != 'opponent' ]]
  then
    # Get team_id
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    # If not found
    if [[ -z $TEAM_ID ]]
    then
      # Insert team into teams
      INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      if [[ $INSERT_TEAM_RESULT == "INSERT 0 1" ]]
      then
        echo "Inserted $OPPONENT into teams."
      fi
    fi
  fi
done
}

INSERT_GAMES_DATA(){
  cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
  do
    if [[ $WINNER != 'winner' ]]
    then
      # Get winner and opponent IDs
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
      if [[ -n $WINNER_ID && -n $OPPONENT_ID ]]
      then
        # Get game ID if it exists
        GAME_ID=$($PSQL "SELECT game_id FROM games WHERE winner_id = $WINNER_ID AND opponent_id = $OPPONENT_ID")
        if [[ -z $GAME_ID ]]
        then
          INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
          if [[ $INSERT_GAME_RESULT == 'INSERT 0 1' ]]
          then
            echo "Inserted game: $WINNER vs $OPPONENT"
          fi
        fi
      fi
    fi
  done
}

INSERT_TEAM_DATA
INSERT_GAMES_DATA