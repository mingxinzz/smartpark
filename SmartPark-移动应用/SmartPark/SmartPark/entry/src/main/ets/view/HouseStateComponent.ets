import DeviceBean from '../common/bean/DeviceBean';
import MainViewModel from '../model/MainViewModel';
import promptAction from '@ohos.promptAction';

@Component
export default struct HouseStateComponent {
  @State deviceBean: DeviceBean | null = null;
  @State isLightOn: boolean = false;
  @State isDeviceOn: boolean = false;
  @State isRestarting: boolean = false;
  private timerId: number = 0;

  // 加载设备数据
  async loadDeviceData() {
    try {
      const data = await MainViewModel.getDeviceData(1);
      this.deviceBean = data;
      this.isLightOn = data.lightStatus === 1;
      this.isDeviceOn = data.moterStatus === 1;
    } catch (error) {
      console.error('获取设备数据失败:', error);
      this.deviceBean = new DeviceBean(
        1,
        '默认设备',
        25.0,
        50.0,
        500,
        0, 0, 0, 0, 0, 0
      );
    }
  }

  aboutToAppear() {
    this.loadDeviceData();
    this.timerId = setInterval(() => {
      this.loadDeviceData();
    }, 5000);
  }

  aboutToDisappear() {
    if (this.timerId) {
      clearInterval(this.timerId);
    }
  }

  // 控制灯光
  private async controlLight(isOn: boolean) {
    try {
      const success = await MainViewModel.controlLight(1, isOn);
      if (success) {
        this.isLightOn = isOn;
        promptAction.showToast({ message: isOn ? '灯已打开' : '灯已关闭' });
      } else {
        promptAction.showToast({ message: '控制失败，请重试' });
      }
    } catch (error) {
      console.error('控制灯光失败:', error);
      promptAction.showToast({ message: '控制发生错误' });
    }
  }

  // 控制设备开关
  private async controlDevice(isOn: boolean) {
    try {
      const success = await MainViewModel.controlMotor(1, isOn);
      if (success) {
        this.isDeviceOn = isOn;
        promptAction.showToast({ message: isOn ? '设备已启动' : '设备已关闭' });
      } else {
        promptAction.showToast({ message: '控制失败，请重试' });
      }
    } catch (error) {
      console.error('控制设备失败:', error);
      promptAction.showToast({ message: '控制发生错误' });
    }
  }

  // 设备重启
  private async restartDevice() {
    if (this.isRestarting) return;
    this.isRestarting = true;

    try {
      // 先关闭设备
      await this.controlDevice(false);
      // 延迟1秒后重新开启
      setTimeout(async () => {
        await this.controlDevice(true);
        this.isRestarting = false;
        promptAction.showToast({ message: '设备重启完成' });
      }, 1000);
    } catch (error) {
      this.isRestarting = false;
      console.error('重启设备失败:', error);
      promptAction.showToast({ message: '重启失败' });
    }
  }

  build() {
    Column({ space: 20 }) {
      Text('园区状态')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
          // .margin({ top: 10 })
        .fontColor('#333333')
        .margin({ top: 20, bottom: 10 })

      // Divider().width('95%')
      Swiper() {
        Image($r('app.media.img'))
          .width('100%')// .height((140))
          .borderRadius(12)
        Image($r('app.media.img_1'))
          .width('100%')// .height((140))
          .borderRadius(12)
        Image($r('app.media.img_2'))
          .width('100%')// .height((140))
          .borderRadius(12)
      }
      .autoPlay(true)
      .height(200)
      .width('100%')
      .indicatorStyle({
        color: Color.Transparent,
        selectedColor: Color.Transparent
        // color: '#CCCCCC',
        // selectedColor: '#4A90E2'
      })
      .interval(3000)
      .indicator(true)
      .margin({ bottom: 20 })

      // Flex({wrap:FlexWrap.Wrap}
      // ){
      // Stack(){


      Column({ space: 16 }) {
        Row() {
          //室内温度
          Column({ space: 8 }) {
            Row({ space: 8 }) {
              Image($r('app.media.temperature'))
                .width(24)
                .height(24)
              Text("室内温度")
                // .fontWeight(FontWeight.Bold)
                .fontSize(16)
                .fontColor('#666666')
            }

            Text(`${this.deviceBean?.temperator}℃`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B6B')
          }
          // .height('10%')
          // .justifyContent(FlexAlign.SpaceBetween)
          // .margin({ top: 20 })
          .width('48%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: '#08000000',
            offsetX: 0,
            offsetY: 2
          })

          //室内湿度
          Column({ space: 8 }) {
            Row({ space: 5 }) {
              Image($r('app.media.humidity'))
                .width(24)
                .height(24)
              Text('室内湿度')
                .fontSize(16)
                .fontColor('#666666')
              // .fontWeight(FontWeight.Bold)
            }

            Text(`${this.deviceBean?.humidity}%`)// .fontSize(20)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4D96FF')
          }
          //   .justifyContent(FlexAlign.SpaceBetween)
          //   .height('10%')
          //   .margin({ top: 20 })
          // }
          .width('48%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: '#08000000',
            offsetX: 0,
            offsetY: 2
          })
        }
        .width('100%')
.margin({left:15})
        Row() {
          //光照强度
          Column({ space: 8 }) {
            Row({ space: 8 }) {
              Image($r('app.media.lightforce'))
                .width(24)
                .height(24)
              Text('光照强度')
                .fontSize(16)
                .fontColor('#666666')
            }
            Text(`${this.deviceBean?.lumination}LUX`)// .fontSize(20)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD166')
          }
          .width('48%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: '#08000000',
            offsetX: 0,
            offsetY: 2
          })
          //员工人数
          Column({ space: 8 }) {
            Row({ space: 5 }) {
              Image($r('app.media.pepole'))
                .width(24)
                .height(24)
              Text('员工人数')
                .fontSize(16)
                .fontColor('#666666')
            }

            Text(`${this.deviceBean?.workerNum}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#06D6A0')
          }
          // .width('50%')
          // .justifyContent(FlexAlign.SpaceBetween)
          // .height('10%')
          .width('48%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: '#08000000',
            offsetX: 0,
            offsetY: 2
          })
        }
      }
      .width('100%')

      //未知人员
      //       Column({space:8}) {
      Row({ space: 12 }) {
        Image($r('app.media.unkownpepole'))// .width(20)
          .width(24)
          .height(24)
        Column() {
          Text('未知人员')
            .fontSize(16)
            .fontColor('#FF6B6B')
          // .fontSize(22)
          // .fontWeight(FontWeight.Bold)
        }

        Text(`${this.deviceBean?.unknownNum}`)
          .fontSize(20)// .fontSize(16)
          .fontColor('#FF6B6B')
      }
      .width('95%')
      .padding(16)
      .backgroundColor('#FFF5F5')
      .borderRadius(12)
      // .shadow({
      //   // radius: 4,
      //   // color: '#08000000',
      //   // offsetX: 0,
      //   // offsetY: 2
      //   // width: 1,
      //   color: '#FFE0E0',
      //   radius: 12
      // })
      .border({
        width: 1,
        color: '#FFE0E0',
        radius: 12
      })
    }

  .width('95%')
  .padding(16)
  .backgroundColor('#FFFFFF')
  .borderRadius(16)
  .shadow({ radius: 10,
  color: '#10000000',
  offsetX: 0,
  offsetY: 4
  })
 .width('100%')
  .height('100%')
  .padding(16)
  .backgroundColor('#F5F7FA')}
          // .width('50%')
          // .justifyContent(FlexAlign.SpaceBetween)
          // .height('10%')

// .borderRadius(20)
//     .shadow({
//       radius:10,
//       color:'#cdcdcd',
//       offsetY:10
//     })
//     .width('95%')
//       .linearGradient({
//         // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
//         colors: [
//           [0xcdcdcd, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
//           [0xffffff, 0.25],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
//         ]
//
//       })
//
//     }
//
//     }
    // .justifyContent(FlexAlign.Start)
    // .width('100%')
    // .height('100%')
    // .padding({left:10,right:10})

}