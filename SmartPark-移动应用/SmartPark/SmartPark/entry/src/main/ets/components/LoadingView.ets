@Component
export struct LoadingView {
  @State rotateAngle: number = 0;

  aboutToAppear() {
    setInterval(() => {
      this.rotateAngle += 30;
      if (this.rotateAngle >= 360) {
        this.rotateAngle = 0;
      }
    }, 100);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.mine'))
        .width(50)
        .height(50)
        .rotate({ angle: this.rotateAngle })
    }
    .width('100%')
    .height(100)
  }
}