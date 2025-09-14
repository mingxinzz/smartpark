@Entry
@Component
struct BorderInnerShadow {
  build() {
    Column() {
      // 模拟内阴影效果
      Stack() {
        // 阴影层
        Column()
          .width('90%')
          .height('90%')
          .border({
            width: 1,
            color: '#1ffff',
            radius: 60
          })

        // 内容层
        Column() {
          Text("模拟内阴影")
            .fontSize(16)
        }
        .width('100%')
        .height('100%')
        .padding(15)
      }
      .width(200)
      .height(120)
      .backgroundColor(Color.White)
      .borderRadius(8)
      .shadow({
        radius: 5,
        color: '#fffff',
        offsetX: 10,
        offsetY: 10
      })
    }
    .width('100%')
    .height('100%')
    .padding(20)
  }
}