export default class DeviceBean {
  deviceId: number;
  //设备id
  name: string;
  //设备名
  temperator: number;
  //室内温度
  humidity: number;
  //室内湿度
  lumination: number;
  //光照

  isRain: number;
  //下雨预警0:正常1:触发警报
  isFire: number;
  //火灾报警0:正常1:触发警报

  moterStatus: number;
  //电机开关状态0:正常1:开启
  lightStatus: number;
  //灯开关 0:正常1:开启

  workerNum: number;
  unknownNum: number;

  constructor(deviceId: number, name: string, temperator: number,
    humidity: number, lumination: number, isRain: number,
    isFire: number, doorStatus: number, lightStatus: number, workerNum: number, unknownNum: number) {
    this.deviceId = deviceId;
    this.name = name;
    this.temperator = temperator;
    this.humidity = humidity;
    this.lumination = lumination;

    this.isRain = isRain;
    this.isFire = isFire;

    this.moterStatus = doorStatus;
    this.lightStatus = lightStatus;

    this.workerNum = doorStatus;
    this.unknownNum = lightStatus;
  }
}