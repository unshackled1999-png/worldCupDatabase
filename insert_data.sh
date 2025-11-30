#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE teams, games")
GET_TEAM_ID() {
  TEAM_NAME=$1

  TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME'")

  if [[ -z $TEAM_ID ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM_NAME')")
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME'")
  fi

  echo $TEAM_ID
}

while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ "$YEAR" == "year" ]]; 
  then
    continue
  fi
  WINNER_ID=$(GET_TEAM_ID "$WINNER")
  OPPONENT_ID=$(GET_TEAM_ID "$OPPONENT")

  INSERT_GAME=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) values($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID,$WINNER_GOALS,$OPPONENT_GOALS);")

  if [[ $INSERT_GAME == "INSERT 0 1" ]]
  then
    echo "Inserted game: $WINNER vs $OPPONENT"
  else
    echo "Failed to insert game: $WINNER vs $OPPONENT"  
  fi
done < games.csv


