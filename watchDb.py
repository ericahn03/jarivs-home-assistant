from pymongo import MongoClient
from MacVersion.device_control import device_control_app
import os

def watchDb():
    uri = os.environ['MONGODB_URI']
    client = MongoClient(uri)

    #print("start watching")

    try: 
        database = client.get_database("Jarvis")
        
        # watching db updates - lights for now
        pipeline = [{"$match": {"operationType": "update"}}]

        # with database.watch(pipeline=pipeline, full_document="updateLookup") as stream:
        with database.watch(full_document="updateLookup") as stream:
            #print("in the watch function")
            for change in stream:
                if 'fullDocument' in change:
                    device = change['fullDocument']
                    deviceId = str(device['_id'])
                    print(device)
                    print(deviceId)
                    print(device['_id'])
                    print(type(device['_id']))
                    if (deviceId == '671e86985217c3c81d2626a7'):
                        device_control_app(device)
                        print("changed status")
                # print(change["fullDocument"])
                # if change["updateDescription"]["updatedFields"].get("status"):
                #     device = change["fullDocument"]
                #     print(device)
                #     device_control_app(device)

    except Exception as e:
        raise Exception("Unable to find document. Error: ", e)
    
if __name__ == "__main__":
    watchDb()