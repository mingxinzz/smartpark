import { TabID, TabItemList } from '../model/TabItem';
import DeviceControlComponent from '../view/DeviceControlComponent';
import HouseStateComponent from '../view/HouseStateComponent';
import { MineComponent } from '../view/MineComponent';

@Entry
@Component
struct MainPage {
  @State pageIndex: number = 0;
  @State receivedToken: string = '';
  @Builder MyTabBuilder(idx: number) {
    Column() {
      Image(idx === this.pageIndex ? TabItemList[idx].icon_selected : TabItemList[idx].icon)
        .width(32)
        .height(32)
      Text(TabItemList[idx].title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.pageIndex === idx ? '#ff40ace6' : '#888')
    }
  }

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      // 首页 - 设备状态
      TabContent() {
        HouseStateComponent({})
      }
      .tabBar(this.MyTabBuilder(TabID.STATE))

      // 设备搜索
      TabContent() {
        DeviceControlComponent()
      }
      .tabBar(this.MyTabBuilder(TabID.MANAGE))

      // 我的页面
      TabContent() {
        MineComponent({
        })
      }
      .tabBar(this.MyTabBuilder(TabID.MINE))
    }
    .barWidth('100%')
    .barMode(BarMode.Fixed)
    .onChange((index) => {
      this.pageIndex = index;
    })
  }
}