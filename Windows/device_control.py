import sys
import os

current_dir = os.path.dirname(os.path.abspath(__file__))
parent_dir = os.path.abspath(os.path.join(current_dir, '..'))
sys.path.append(parent_dir)

from updateDb import updateDb
import requests

url = "https://api.lifx.com/v1/lights/d073d53ca469/state"
content_type = "application/json"
authorization = "Bearer c39df191b13bbdd7ab715f903d9924994419f53ef1b86850ddfade1e7078a943"

def light_turn_on():

    try:

        payload = {
            "power": "on"
        }

        headers = {
        "accept": "text/plain",
        "content-type": content_type,
        "Authorization": authorization
        }

        response = requests.put(url, json=payload, headers=headers).json()
        print(response)
        return response
    except:
        print("something went wrong")
        return False
    
def light_turn_off():
    try:
        payload = {
            "power": "off"
        }

        headers = {
            "accept": "text/plain",
            "content-type": content_type,
            "Authorization": authorization
        }

        response = requests.put(url, json=payload, headers=headers).json()
        return response
    except:
        print("something went wrong")
        return False

def device_control_voice(prompt):
    if (prompt.find('light') != -1 or prompt.find('lightbulb') != -1) and (prompt.find('turn on') != -1 or prompt.find('turnon') != -1):
        lightStatus = light_turn_on()
        if lightStatus:
            updateDb("on")
            return lightStatus, "on"
        return 'something went wrong', None
    elif (prompt.find('light') != -1 or prompt.find('lightbulb') != -1) and (prompt.find('turn off') != -1 or prompt.find('turnoff') != -1):
        lightStatus = light_turn_off()
        if lightStatus:
            updateDb("off")
            return lightStatus, "off"
        return 'something went wrong', None
    return "not controlling device"
    
def device_control_app(dbDocument):
    match dbDocument["type"]:
        case "light":
            print("case light")
            if dbDocument["status"] == "on":
                print("turning on")
                lightStatus = light_turn_on()
                return lightStatus
            elif dbDocument["status"] == "off":
                print("turning off")
                lightStatus = light_turn_off()
                return lightStatus
            else:
                return "we cannot support this action for now"
        case "ac":
            return "you are connected to the ac API"
    print("after match function")
        
# main function for testing purposes
if __name__ == "__main__":
    control = device_control_voice("turn off the light")
    print(control)