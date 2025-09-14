import { InfoItem, MineItemList } from "../model/MainItemList";

@Component
export struct MineComponent{
  @State nickname:string='管理员1';
  build() {
    Column(){
      Column(){
        Text(this.nickname)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
      }
      .width('95%')
      .margin(20)

      Column(){
        List(){
          ForEach(MineItemList,(item:InfoItem)=>{
            ListItem(){
              Row(){
                Row(){
                  Text(item.title)
                    .fontSize(22)
                }
                Image($r('app.media.right'))
                  .width(30)
                  .height(30)
              }
              .width('100%')
              .height(52)
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .border({
              width:{bottom:1},
              color:Color.White
            })
          },(item:InfoItem)=>item.id.toString())
        }
        .margin(10)
      }.width('95%')
      .border({
        radius:{
          topLeft:24,
          topRight:24
        }
      })
      .width('100%')
      .height('90%')
    }
    .width('100%')
    .height('100%')
  }
}