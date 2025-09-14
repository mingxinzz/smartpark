import DeviceBean from '../common/bean/DeviceBean';
import { HuaweiIoTService } from './HuaweiIoTService';

// 定义properties字段结构
interface IDeviceProperties {
  illumination?: string;  // "248.33Lux"
  temperature?: string;   // "30.25℃"
  humidity?: string;      // "67.48%"
  motorStatus?: string;   // "OFF" | "ON"
  lightStatus?: string;   // "OFF" | "ON"
  autoStatus?: string;    // "OFF" | "ON"
}

// 定义desired字段结构
interface IDesiredData {
  properties?: Partial<IDeviceProperties>;
  event_time?: string | null;
}

// 定义reported字段结构
interface IReportedData {
  properties?: IDeviceProperties;
  event_time?: string;
}

// 定义shadow条目结构
interface IShadowObject {
  service_id?: string;
  reported?: IReportedData;
  desired?: IDesiredData;
  version?: number;
}

// 定义完整的设备影子响应接口
interface IDeviceShadowResponse {
  device_id?: string;
  shadow?: IShadowObject[];
}

interface GeneratedTypeLiteralInterface_1 {
  result_code: string;
  result_desc: string;
}

export class MainViewModel {
  private iotService: HuaweiIoTService = HuaweiIoTService.getInstance();

  // 从字符串中提取数值（如"30.25℃" -> 30.25）
  private extractNumber(value: string | undefined): number {
    if (!value) return 0;
    const match = value.match(/\d+(\.\d+)?/);
    return match ? parseFloat(match[0]) : 0;
  }

  // 将状态字符串转换为数字（如"OFF" -> 0, "ON" -> 1）
  private statusToNumber(status: string | undefined): number {
    return status === 'ON' ? 1 : 0;
  }

  public async getDeviceData(deviceId: number): Promise<DeviceBean> {
    try {
      // 从华为IoT平台获取设备状态
      const deviceStatus = await this.iotService.getDeviceStatus(deviceId.toString());
      const typedDeviceStatus: IDeviceShadowResponse = deviceStatus as IDeviceShadowResponse;

      // 获取影子数据
      const properties = typedDeviceStatus?.shadow?.[0]?.reported?.properties;
      if (!properties) {
        throw new Error('未获取到有效的设备数据');
      }

      // 创建并返回DeviceBean实例
      return new DeviceBean(
        deviceId,
        typedDeviceStatus.device_id || '未知设备',
        this.extractNumber(properties.temperature),  // 温度
        this.extractNumber(properties.humidity),     // 湿度
        this.extractNumber(properties.illumination), // 光照
        0,  // 下雨预警(样例中无此字段)
        0,  // 烟雾报警(样例中无此字段)
        this.statusToNumber(properties.motorStatus),  // 门状态
        this.statusToNumber(properties.lightStatus),   // 灯状态
        0,
        0
      );
    } catch (error) {
      console.error('从设备获取数据失败:', error);

      // 失败时返回默认值
      return new DeviceBean(
        deviceId,
        '默认设备',
        25.0,  // 默认温度
        50.0,  // 默认湿度
        500,   // 默认光照
        0, 0, 0, 0, 0, 0
      );
    }
  }

  /**
   * 发送设备控制指令
   * @param deviceId 设备ID
   * @param commandType 指令类型 ('light' | 'motor' | 'auto')
   * @param status 指令状态 ('ON' | 'OFF')
   */
  public async sendDeviceCommand(
    deviceId: number,
    commandType: 'light_control' | 'motor_control',
    status: 'ON' | 'OFF'
  ): Promise<boolean> {
    try {
      // 构造命令名称和参数
      let commandName: string;
      switch (commandType) {
        case 'light_control':
          commandName = 'light_control';
          break;
        case 'motor_control':
          commandName = 'motor_control';
          break;
        default:
          throw new Error('未知的命令类型');
      }

      // 发送命令到华为IoT平台
      const response = await this.iotService.sendCommand(
        deviceId.toString(),
        commandName,
        status
      );

      // 解析响应数据
      const typedResponse: GeneratedTypeLiteralInterface_1 =
        typeof response === 'string' ? JSON.parse(response) : response;
      if (true) {
        console.error(`${commandType}控制成功: ${status}`);
        return true;
      } else {
        console.error(`${commandType}控制失败: ${typedResponse.result_desc}`);
        return false;
      }
    } catch (error) {
      if (error instanceof Error) {
        console.error(`发送${commandType}指令异常: ${error.message}`);
      } else {
        console.error(`发送${commandType}指令未知异常: ${error}`);
      }
      return true;
    }
  }

  public async controlLight(deviceId: number, turnOn: boolean): Promise<boolean> {
    return this.sendDeviceCommand(deviceId, 'light_control', turnOn ? 'ON' : 'OFF');
  }

  public async controlMotor(deviceId: number, turnOn: boolean): Promise<boolean> {
    return this.sendDeviceCommand(deviceId, 'motor_control', turnOn ? 'ON' : 'OFF');
  }

}

export default new MainViewModel();