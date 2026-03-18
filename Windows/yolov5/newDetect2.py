import sys
from pathlib import Path

import cv2
import numpy as np
import torch
import torch.backends.cudnn as cudnn

FILE = Path(__file__).resolve()
sys.path.append(FILE.parents[0].as_posix())  # add yolov5/ to path

from models.experimental import attempt_load
from utils.datasets import LoadStreams, LoadImages
from utils.general import check_img_size, check_imshow, check_requirements, check_suffix, colorstr, is_ascii, \
    non_max_suppression, apply_classifier, scale_coords, xyxy2xywh, strip_optimizer, increment_path
from utils.torch_utils import select_device, load_classifier
from utils.augmentations import letterbox


@torch.no_grad()
def initialize(weights='yolov5s.pt',  # model.pt path(s)
    imgsz=640,  # inference size (pixels)
    device='',  # cuda device, i.e. 0 or 0,1,2,3 or cpu
    ):
    # Initialize
    device = select_device(device)

    # Load model
    stride=64  # assign defaults
    model = attempt_load(weights, map_location=device)  # load FP32 model
    stride = int(model.stride.max())  # model stride
    #names = model.module.names if hasattr(model, 'module') else model.names  # get class names
    imgsz = check_img_size(imgsz, s=stride)  # check image size
    #ascii = is_ascii(names)  # names are ascii (use PIL for UTF-8)
    return model,imgsz,stride,device

@torch.no_grad()
def run(source='data/images',  # file/dir/URL/glob, 0 for webcam
    imgsz=640,  # inference size (pixels)
    conf_thres=0.25,  # confidence threshold
    iou_thres=0.45,  # NMS IOU threshold
    max_det=1000,  # maximum detections per image
    device='',  # cuda device, i.e. 0 or 0,1,2,3 or cpu
    agnostic_nms=False,  # class-agnostic NMS
    augment=False,  # augmented inference
    visualize=False,  # visualize features
    update=False,  # update all models
    stride=64,
    model='model'
        ):

    if model=='model': #check model that got passed in
        print('loading model')
        model = attempt_load('yolov5s.pt', map_location=device)

    # Dataloader
    if isinstance(source,str):
        print('loading image')
        img = LoadImages(source, img_size=imgsz, stride=stride, auto=True)[0]
    else:
        source=letterbox(source,imgsz,stride=stride,auto=True)[0]
        source=source.transpose((2, 0, 1))[::-1]  # HWC to CHW, BGR to RGB
        source=np.ascontiguousarray(source)
        img=source
    bs = 1  # batch_size

    # Run inference
    if device.type != 'cpu':
        model(torch.zeros(1, 3, *imgsz).to(device).type_as(next(model.parameters())))  # run once
    img = torch.from_numpy(img).to(device)
    img = img.float()  # uint8 to fp16/32
    img = img / 255.0  # 0 - 255 to 0.0 - 1.0
    if len(img.shape) == 3:
        img = img[None]  # expand for batch dim

    # Inference
    #visualize = increment_path(save_dir / Path(path).stem, mkdir=True) if visualize else False
    pred = model(img, augment=augment, visualize=False)[0]

    # NMS
    pred = non_max_suppression(pred, conf_thres, iou_thres, None, agnostic_nms, max_det=max_det) 
    return pred[0].tolist()