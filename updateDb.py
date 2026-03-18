import os
from pymongo import MongoClient
def updateDb(status):
    uri = os.environ['MONGODB_URI']
    client = MongoClient(uri)
    try:
        database = client["Jarvis"]
        collection = database["Devices"]

        query = {"name": "light1"}
        newValue = {"$set": {"status": status}}
        collection.update_one(query, newValue)

    except Exception as e:
        raise Exception("Error: ", e)

    return "connected"

if __name__ == "__main__":
    updateDb()
