#!/bin/bash
echo "Importing data from JSON to MongoDB..."

/opt/homebrew/bin/mongoimport --uri=<your own connection string to MongoDB>
if [ $? -ne 0 ]; then
  echo "Failed to import Rooms data."
  exit 1
fi

/opt/homebrew/bin/mongoimport --uri=<your own connection string to MongoDB>
if [ $? -ne 0 ]; then
  echo "Failed to import Devices data."
  exit 1
fi

echo "Data imported successfully!"
