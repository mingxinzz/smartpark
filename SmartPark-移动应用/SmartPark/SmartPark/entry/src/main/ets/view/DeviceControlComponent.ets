import DeviceBean from '../common/bean/DeviceBean';
import MainViewModel from '../model/MainViewModel';
import promptAction from '@ohos.promptAction';


@Component
export default struct DeviceControlComponent {
  @State deviceBean: DeviceBean | null = null;
  @State isLightOn: boolean = false;
  @State isDeviceOn: boolean = false;
  @State isRestarting: boolean = false;
  private timerId: number = 0;
  // 构建状态项组件
  @Builder
  buildStatusItem( text: string) {
    Row({ space: 12 }) {
      Text(text)
        .fontSize(16)
        .fontColor('#666666')
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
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

  build() {
    Column({ space: 16 }) {
      Text('控制台')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        // .fontColor(Color.Blue)
        // .margin({ top:10 })

        .margin({top:20,bottom:10})
        .fontColor('#333333')
      // Divider().width('95%')


      Swiper(){
        Image($r('app.media.img_4'))
          .width('100%')
          .borderRadius(12)
        Image($r('app.media.img_5'))
          .width('100%')
          .borderRadius(12)
        // .height((140))
        Image($r('app.media.img_3'))
          .width('100%')
          .borderRadius(12)
        // .height((140))
      }
      .autoPlay(true)
      .height(200)
      .width('100%')
      .indicatorStyle({
        // color: Color.Transparent,
        // selectedColor: Color.Transparent
        color: '#CCCCCC',
        selectedColor: '#4A90E2'
      })
      .indicator(true)
      .interval(3000)
      .margin({bottom:20})

Column({space:12}){
  // 设备开关
  Row() {
    Row({space:8}){
      Image($r('app.media.switch'))
        .width(24)
        .height(24)

        .objectFit(ImageFit.Contain)
      Text('设备开关：')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
    }
    .layoutWeight(1)
    Toggle({ type: ToggleType.Switch, isOn: this.isDeviceOn })
      .onChange(async (isOn: boolean) => {
        await this.controlDevice(isOn);
      })
  }
  // .width('95%')
  // .justifyContent(FlexAlign.SpaceBetween)
  .width('100%')
  .padding(16)
  .backgroundColor('#FFFFFF')
  .borderRadius(12)
  .shadow({
    radius: 8,
    color: '#10000000',
    offsetX: 0,
    offsetY: 2
  })
  // .borderRadius(12)

  // 开关灯
  Row() {
    Row({space:8}){
      Image($r('app.media.light'))
        // .width(20)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
      Text('开关灯：')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
    }
    .layoutWeight(1)

    Toggle({ type: ToggleType.Switch, isOn: this.isLightOn })
      .onChange(async (isOn: boolean) => {
        await this.controlLight(isOn);
      })
  }
  .width('100%')
  .padding(16)
  .backgroundColor('#FFFFFF')
  .borderRadius(12)
  .shadow({
    radius: 8,
    color: '#10000000',
    offsetX: 0,
    offsetY: 2})
}.borderRadius(5)
.width('95%')
.linearGradient({
  colors: [
    [0xcdcdcd, 0.0],
    [0xffffff, 0.25],
  ]

})

      // Blank()
      Column({space:12}) {
        this.buildStatusItem('当前设备已运行12h')
        this.buildStatusItem( '当前灯光已开启4h')
        this.buildStatusItem( '无安全隐患')
        this.buildStatusItem( '无可疑人员')
        this.buildStatusItem( '园区正常运行中')
      }
      .width('95%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#10000000',
        offsetX: 0,
        offsetY: 2
      })

    }
    .justifyContent(FlexAlign.Start)
    .width('100%')
    .height('100%')
    .padding({left:10,right:10})
  }
}