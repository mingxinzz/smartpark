import { Router, router } from '@kit.ArkUI';
import promptAction from '@ohos.promptAction';
import http from '@ohos.net.http';
import { HuaweiIoTService } from '../model/HuaweiIoTService';

// 定义认证相关接口
interface IAuthUserDomain {
  name: string;
}

interface IAuthUser {
  domain: IAuthUserDomain;
  name: string;
  password: string;
}

interface IAuthPassword {
  user: IAuthUser;
}

interface IAuthIdentity {
  methods: string[];
  password: IAuthPassword;
}

// Scope 相关接口
interface IAuthScopeDomain {
  id: string;
}

interface IAuthScope {
  domain: IAuthScopeDomain;
}

interface GeneratedTypeLiteralInterface_1 {
  identity: IAuthIdentity;
  scope: IAuthScope
}

interface IAuthRequest {
  auth: GeneratedTypeLiteralInterface_1;
}

@Entry
@Component
struct Index {
  @State message: string = '欢迎登录';
  @State userName: string = 'smarthomeuser';
  @State password: string = 'smarthomeuser!123';
  @State isLoading: boolean = false;
  @State errorMessage: string = '';

  private correctUsername: string = 'smarthomeuser';
  private correctPassword: string = 'smarthomeuser!123';

  build() {
    Row() {
      Column({ space: 20 }) {
        Text(this.message)
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 40 })

        Column() {
          Text('用户名')
            .fontSize(16)
            .fontColor('#666')
            .margin({ bottom: 8 })
          TextInput({ placeholder: '请输入用户名' })
            .width('100%')
            .height(50)
            .borderRadius(8)
            .backgroundColor('#f5f5f5')
            .padding({ left: 15, right: 15 })
            .onChange((value: string) => {
              this.userName = value;
            })
        }
        .width('80%')

        Column() {
          Text('密码')
            .fontSize(16)
            .fontColor('#666')
            .margin({ bottom: 8 })
          TextInput({ placeholder: '请输入密码' })
            .type(InputType.Password)
            .width('100%')
            .height(50)
            .borderRadius(8)
            .backgroundColor('#f5f5f5')
            .padding({ left: 15, right: 15 })
            .onChange((value: string) => {
              this.password = value;
            })
        }
        .width('80%')

        if (this.errorMessage) {
          Text(this.errorMessage)
            .fontSize(14)
            .fontColor('#ff4d4f')
            .margin({ top: 10 })
        }

        Button(this.isLoading ? '登录中...' : '登录')
          .type(ButtonType.Capsule)
          .width('80%')
          .height(50)
          .backgroundColor('#1890ff')
          .opacity(this.isLoading ? 0.7 : 1)
          .margin({ top: 30 })
          .onClick(() => {
            if (!this.isLoading) {
              this.handleLogin();
            }
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .height('100%')
  }

  private async handleLogin() {
    if (!this.userName.trim() || !this.password.trim()) {
      this.errorMessage = '用户名和密码不能为空';
      return;
    }
    this.isLoading = true;
    this.errorMessage = '';

    let httpRequest: http.HttpRequest | null = null;
    try {
      httpRequest = http.createHttp();
      const requestBody: IAuthRequest = {
        auth: {
          identity: {
            methods: ["password"],
            password: {
              user: {
                domain: {
                  name: "GT-BronyaLCH111"
                },
                name: "smarthomeuser",
                password: "smarthomeuser!123"
              }
            }
          },
          scope: {
            domain: { id: "329ab24f3c5f415d9475558606c2d8cc" }
          }
        }
      };

      const response = await httpRequest.request(
        'https://iam.cn-south-1.myhuaweicloud.com/v3/auth/tokens',
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
          },
          readTimeout: 60000,
          connectTimeout: 60000,
          extraData: JSON.stringify(requestBody)
        }
      );

      if (response.responseCode === 201) {
        const token: string = response.header['x-subject-token'];
        if (token) {
          console.info('Token获取成功:', token);
          HuaweiIoTService.getInstance().setToken(token);
          promptAction.showToast({
            message: '登录成功',
            duration: 2000
          });
          router.pushUrl({
            url: 'pages/MainPage',
            params: {
              userName: 'smarthomeuser',
              token: token
            }
          });
        } else {
          throw new Error('Token未找到');
        }
      } else {
        throw new Error(`登录失败: ${response.responseCode} - ${response.result.toString()}`);
      }
    } catch (error) {
      console.error('登录异常:', error);
      this.errorMessage = '登录失败，请检查网络或凭据';
    } finally {
      this.isLoading = false;
      if (httpRequest) {
        httpRequest.destroy();
      }
    }
  }
}