export interface AccelerateBannerProps {
  message: string;
  buttonLabel: string;
  onTap: () => void;
}

@Component
export struct AccelerateBanner {
  private message: string;
  private buttonLabel: string;
  private onTap: () => void;

  build() {
    Row({ space: 12 }) {
      Column() {
        Text('更换商品 加速打卡')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#292929');

        Text(this.message)
          .fontSize(12)
          .fontColor('#606872')
          .margin({ top: 4 });
      }
      .flex({ grow: 1 });

      Button(this.buttonLabel)
        .type(ButtonType.Capsule)
        .backgroundColor('#12C79B')
        .fontColor('#FFFFFF')
        .width(96)
        .height(34)
        .onClick(() => this.onTap());
    }
    .padding(16)
    .backgroundColor('#E6FFF6')
    .borderRadius(24)
    .shadow({ radius: 16, color: '#1400BFA5', offsetX: 0, offsetY: 4 });
  }
}
