import sensor
import image
import lcd
import KPU as kpu
import time
from Maix import FPIOA, GPIO
import gc
from fpioa_manager import fm
from board import board_info
import utime
from machine import UART

# 初始化串口
uart = UART(UART.UART1, 115200, 8, 0, 1, timeout=1000, read_buf_len=4096)
fm.register(6, fm.fpioa.UART1_TX)
fm.register(7, fm.fpioa.UART1_RX)

# 加载模型
task_fd = kpu.load("/sd/FaceDetection.smodel")
task_ld = kpu.load("/sd/FaceLandmarkDetection.smodel")
task_fe = kpu.load("/sd/FeatureExtraction.smodel")

clock = time.clock()

# 按键初始化
fm.register(board_info.BOOT_KEY, fm.fpioa.GPIOHS0)
key_gpio = GPIO(GPIO.GPIOHS0, GPIO.IN)
start_processing = False
BOUNCE_PROTECTION = 50

def set_key_state(*_):
    global start_processing
    start_processing = True
    utime.sleep_ms(BOUNCE_PROTECTION)

key_gpio.irq(set_key_state, GPIO.IRQ_RISING, GPIO.WAKEUP_NOT_SUPPORT)

# 摄像头初始化
lcd.init()
sensor.reset()
sensor.set_pixformat(sensor.RGB565)
sensor.set_framesize(sensor.QVGA)
sensor.set_hmirror(1)
sensor.set_vflip(1)
sensor.run(1)

# 人脸检测参数
anchor = (1.889, 2.5245, 2.9465, 3.94056, 3.99987, 5.3658, 5.155437,
          6.92275, 6.718375, 9.01025)
dst_point = [(44, 59), (84, 59), (64, 82), (47, 105),
             (81, 105)]  # 标准人脸关键点位置
a = kpu.init_yolo2(task_fd, 0.5, 0.3, 5, anchor)

img_lcd = image.Image()
img_face = image.Image(size=(128, 128))
a = img_face.pix_to_ai()

record_ftr = []
record_ftrs = []
names = ['worker1', 'worker2', 'workerr3', 'worker4', 'worker5',
         'worker6', 'worker7', 'worker8', 'worker9', 'worker10']

ACCURACY = 85  # 识别准确率阈值

while True:
    img = sensor.snapshot()
    clock.tick()
    code = kpu.run_yolo2(task_fd, img)

    if code:
        for i in code:
            # 裁剪并调整人脸大小
            a = img.draw_rectangle(i.rect())
            face_cut = img.cut(i.x(), i.y(), i.w(), i.h())
            face_cut_128 = face_cut.resize(128, 128)
            a = face_cut_128.pix_to_ai()

            # 人脸关键点检测
            fmap = kpu.forward(task_ld, face_cut_128)
            plist = fmap[:]
            le = (i.x() + int(plist[0] * i.w() - 10), i.y() + int(plist[1] * i.h()))
            re = (i.x() + int(plist[2] * i.w()), i.y() + int(plist[3] * i.h()))
            nose = (i.x() + int(plist[4] * i.w()), i.y() + int(plist[5] * i.h()))
            lm = (i.x() + int(plist[6] * i.w()), i.y() + int(plist[7] * i.h()))
            rm = (i.x() + int(plist[8] * i.w()), i.y() + int(plist[9] * i.h()))

            # 在图像上绘制关键点
            a = img.draw_circle(le[0], le[1], 4)
            a = img.draw_circle(re[0], re[1], 4)
            a = img.draw_circle(nose[0], nose[1], 4)
            a = img.draw_circle(lm[0], lm[1], 4)
            a = img.draw_circle(rm[0], rm[1], 4)

            # 对齐人脸到标准位置
            src_point = [le, re, nose, lm, rm]
            T = image.get_affine_transform(src_point, dst_point)
            a = image.warp_affine_ai(img, img_face, T)
            a = img_face.ai_to_pix()
            del (face_cut_128)

            # 计算人脸特征向量
            fmap = kpu.forward(task_fe, img_face)
            feature = kpu.face_encode(fmap[:])

            # 与已记录的特征比较
            scores = []
            for j in range(len(record_ftrs)):
                score = kpu.face_compare(record_ftrs[j], feature)
                scores.append(score)

            max_score = 0
            index = 0
            for k in range(len(scores)):
                if max_score < scores[k]:
                    max_score = scores[k]
                    index = k

            if max_score > ACCURACY:
                # 在图像上显示识别结果
                a = img.draw_string(i.x(), i.y(), names[index], color=(0, 255, 0), scale=2)
                # 通过串口发送识别结果
                uart.write(names[index] + "\n")
                print(names[index] + "\n")
            else:
                a = img.draw_string(i.x(), i.y(), "Unknown", color=(255, 0, 0), scale=2)
                uart.write("Unknown")
                print("Unknown")
                #received = uart.read()  # 读取回环数据
                #if received:
                    #print("发送成功，收到回环数据:", received.decode())
                #else:
                    #print("发送失败")

            # 如果按键按下，记录当前人脸特征
            if start_processing:
                record_ftr = feature
                record_ftrs.append(record_ftr)
                start_processing = False
                uart.write("New face registered\n")
                print("New face registered\n")

            break

    # 显示帧率
    fps = clock.fps()
    a = lcd.display(img)
    gc.collect()
