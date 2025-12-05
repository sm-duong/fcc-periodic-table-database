#!/usr/bin/env bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

INPUT="$1"
QUERY=""

if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
  # atomic number
  QUERY="SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
         FROM elements e
         JOIN properties p USING(atomic_number)
         JOIN types t USING(type_id)
         WHERE e.atomic_number = $INPUT;"
else
  # use ILIKE to get a perfect match and avoid partials
  QUERY="WITH pick AS (
           SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
           FROM elements e
           JOIN properties p USING(atomic_number)
           JOIN types t USING(type_id)
           WHERE e.symbol ILIKE '$INPUT' OR e.name ILIKE '$INPUT'
           LIMIT 1
         )
         SELECT * FROM pick;"
fi

RESULT="$($PSQL "$QUERY")"

if [[ -z "$RESULT" ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS="|" read -r ANAME NAME SYMBOL TYPE MASS MELT BOIL <<< "$RESULT"

echo "The element with atomic number $ANAME is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
