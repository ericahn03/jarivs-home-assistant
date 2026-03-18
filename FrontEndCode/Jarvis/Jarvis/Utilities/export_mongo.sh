#!/bin/bash
echo "Exporting data from MongoDB to JSON..."

/opt/homebrew/bin/mongoexport --uri=<$MONGO_URI>
if [ $? -ne 0 ]; then
  echo "Failed to export Rooms data."
  exit 1
fi

/opt/homebrew/bin/mongoexport --uri=<$MONGO_URI>
if [ $? -ne 0 ]; then
  echo "Failed to export Devices data."
  exit 1
fi

echo "Data exported successfully!"
