import http from '@ohos.net.http';

// 定义命令参数接口
interface IParas {
  onoff: boolean | number | string;
}

// 定义命令请求体接口
interface ICommandRequestBody {
  service_id: string;
  command_name: string;
  paras: IParas;
}

export class HuaweiIoTService {
  private static instance: HuaweiIoTService;
  private token: string = '';

  private constructor() {}

  public static getInstance(): HuaweiIoTService {
    if (!HuaweiIoTService.instance) {
      HuaweiIoTService.instance = new HuaweiIoTService();
    }
    return HuaweiIoTService.instance;
  }

  public setToken(token: string): void {
    this.token = token;
    console.info('Token已设置');
  }

  public getToken(): string {
    return this.token;
  }

  public isTokenValid(): boolean {
    return !!this.token;
  }

  public async getDeviceStatus(deviceId: string): Promise<string> {
    if (!this.isTokenValid()) {
      throw new Error('Token未设置或已过期');
    }
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(
        `https://fd4d1cc327.st1.iotda-app.cn-south-1.myhuaweicloud.com:443/v5/iot/0118e8fbc8b64e15b7ad33bb1d5629db/devices/6846cefba72147363d87b38c_rk206/shadow`,
        {
          method: http.RequestMethod.GET,
          header: {
            'X-Auth-Token': this.token,
            'Content-Type': 'application/json'
          },
          readTimeout: 60000,
          connectTimeout: 60000
        }
      );

      if (response.responseCode === 200) {
        return JSON.parse(response.result.toString());
      } else {
        throw new Error(`获取设备状态失败: ${response.responseCode}`);
      }
    } finally {
      httpRequest.destroy();
    }
  }

  public async sendCommand(deviceId: string, commandName: string, onoff: string): Promise<string> {
    if (!this.isTokenValid()) {
      throw new Error('Token未设置或已过期');
    }

    const httpRequest = http.createHttp();
    const requestBody: ICommandRequestBody = {
      service_id: "smart_home_serve",
      command_name: commandName,
      paras: { onoff: onoff }
    };

    console.error(JSON.stringify(requestBody));
    try {
      const response = await httpRequest.request(
        `https://fd4d1cc327.st1.iotda-app.cn-south-1.myhuaweicloud.com:443/v5/iot/0118e8fbc8b64e15b7ad33bb1d5629db/devices/6846cefba72147363d87b38c_rk206/commands`,
        {
          method: http.RequestMethod.POST,
          header: {
            'X-Auth-Token': this.token,
            'Content-Type': 'application/json'
          },
          extraData: JSON.stringify(requestBody),
          readTimeout: 60000,
          connectTimeout: 60000
        }
      );

      if (response.responseCode === 200 || response.responseCode === 202) {
        return JSON.parse(response.result.toString());
      } else {
        throw new Error(`命令下发失败: ${response.responseCode}`);
      }
    } finally {
      httpRequest.destroy();
    }
  }
}