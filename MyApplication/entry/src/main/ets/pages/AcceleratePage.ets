@Component
export struct AcceleratePage {
  build() {
    Column({ space: 16 }) {
      Text('加速任务中心')
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .padding({ top: 40 });

      Text('在这里配置短周期礼品与任务加速策略，敬请期待。')
        .fontSize(16)
        .padding({ left: 24, right: 24 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA');
  }
}
