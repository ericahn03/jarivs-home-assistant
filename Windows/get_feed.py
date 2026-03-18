#Reused Senior Research AUV Code
#Will Kohn

import sys
import os
from math import floor,ceil
import cv2 as cv
import numpy as np
import pyrealsense2 as rs
from Windows.yolov5.newDetect import run as findObjects
import time
from Windows.yolov5.newDetect2 import initialize as makeModel
import tkinter as tk
from PIL import Image,ImageTk
from threading import Thread

weightsPath='yolov5\\yolov5s.pt'

def calcDimens(arr):
    if arr[0]<0:arr[0]=0
    if arr[2]>639:arr[2]=639
    if arr[1]<0:arr[1]=0
    if arr[3]>479:arr[3]=479
    return [round(x) for x in arr[0:4]]+arr[4:]

def objects(): #is the object in frame
    frames=pipeline.wait_for_frames() #grab frames from depth camera
    depth=frames.get_depth_frame()
    depthImage=cv.cvtColor(cv.applyColorMap(cv.convertScaleAbs(np.asanyarray(depth.get_data()),alpha=.03),cv.COLORMAP_RAINBOW),cv.COLOR_BGR2RGB)
    color=np.asanyarray(frames.get_color_frame().get_data())

    #list of lists: x1, y1, x2, y2, confidence, class number
    labels,annotated=findObjects(model=model,source=color,imgsz=imgsz,stride=stride,device=device)
    objs,objLabels=[],[]
    for x in labels:
        #if x[5]==0: #class number is 6th val in list, this finds people on default model
        objLabels+=[calcDimens(x)]
    
    objs=[cv.resize(cv.cvtColor(color[y[1]:y[3],y[0]:y[2]],cv.COLOR_BGR2RGB),(640,480)) for y in objLabels]

    if not objs: return False,False,labels,annotated,depthImage,False
    else: return objs,objLabels,labels,annotated,depthImage,depth


def calcDist(snips,trueDepth,bounds): #calculate angle to object and distance
    objDepths=[]
    for x in range(len(snips)):
        depths=[]
        for y in range(bounds[x][0],bounds[x][2]):
            for z in range(bounds[x][1],bounds[x][3]):
                depths+=[trueDepth.get_distance(y,z)]
        objDepths+=[np.percentile(depths,25)]

    close_dist=min(objDepths)
    closest=bounds[objDepths.index(close_dist)]

    midpoints=((closest[2]-closest[0])/2+closest[0],(closest[3]-closest[1])/2+closest[1])
    #print('midpoints', midpoints)
    horizBearing=-((midpoints[0]-320)/320)*43.5 #FOV of camera is 87x58 deg
    vertBearing=-((midpoints[1]-240)/240)*29 #middle post doesn't reach far enough down
    #can use law of cosines if I want to get exact angle between two outside posts
    #using relative bearing, not absolute, could make it absolute with an IMU

    return close_dist,(horizBearing,vertBearing)

def feed_loop(root,canvas,t,UItype):
    try:
        #set up camera, 480x640 default
        pipeline=rs.pipeline()
        config=rs.config()
        config.enable_stream(rs.stream.depth,640,480,rs.format.z16,30)
        config.enable_stream(rs.stream.color,640,480,rs.format.bgr8,30)
        profile=pipeline.start(config) 
        model,imgsz,stride,device=makeModel(weights=weightsPath)
        camera=True
    except:
        camera=False

    frameCount=0
    while True:
        if not t.is_alive(): sys.exit()
        startTime=time.time()
        try:
            canvas.delete('all')
            if UItype=='depth' and camera:
                snips,bounds,labels,color,stereo,trueDepth=objects()
                colorImage=ImageTk.PhotoImage(Image.fromarray(color))
                stereoImage=ImageTk.PhotoImage(Image.fromarray(stereo))
                if not isinstance(snips,bool):
                    distance,bearing=calcDist(snips,trueDepth,bounds)
                    canvas.create_text(650,50,tag='txt2',anchor=tk.NW,fill='white',text=f'Distance: {distance:.2f}m',font='Impact 16')
                    canvas.create_text(650,100,tag='txt3',anchor=tk.NW,fill='white',text=f'Relative bearing: {bearing[0]:.2f}x{bearing[1]:.2f} deg',font='Impact 16')
                canvas.create_image(0,0,anchor=tk.NW,image=colorImage)
                canvas.create_image(0,960,anchor=tk.SW,image=stereoImage)
                canvas.create_text(650,0,tag='txt1',anchor=tk.NW,fill='white',text=f'{frameCount}: {len(labels)} object(s) detected in {round(time.time()-startTime,4)} secs',font='Impact 16')
            
            #add else with default UI here
            else:
                canvas.create_text(650,0,tag='txt1',anchor=tk.NW,fill='white',text=f'{frameCount}',font='Impact 16')
                canvas.create_text(0,0,tag='txt2',anchor=tk.NW,fill='white',text='Prompt from user:',font='Impact 16')

            canvas.pack()
            root.update()
        except: os._exit(0);sys.exit()
        frameCount+=1

def start_feed(t,UItype):
    root=tk.Tk()
    root.title('Jarvis UI')
    root.geometry('1280x640')
    root.configure(bg='black')
    root.attributes('-fullscreen',False)
    root.bind('<Escape>',lambda x: root.destroy())
    canvas=tk.Canvas(root,height='640',width='1280')
    canvas.configure(bg='black')
    canvas.pack()
    root.update()

    feed_loop(root,canvas,t,UItype)

if __name__=='__main__':
    start_feed()
