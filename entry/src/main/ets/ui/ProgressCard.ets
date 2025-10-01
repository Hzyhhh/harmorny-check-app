import { ProgressSnapshot } from '../viewmodel/ProgressModel';

export interface ProgressCardProps {
  progress: ProgressSnapshot;
  onCheckIn: () => void;
  onGiftTap: () => void;
}

@Component
export struct ProgressCard {
  private progress: ProgressSnapshot;
  private onCheckIn: () => void;
  private onGiftTap: () => void;

  build() {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 6 }) {
          Text('完成365天打卡任务 白拿好礼')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#292929');

          Text(`${this.progress.giftName}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333');

          Row() {
            Text(`已坚持 ${this.progress.daysPersisted} 天`)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#12C79B');
          }

          Text(`挑战进度 ${this.progress.percentage}%，距离拿奖还差 ${this.progress.remainingDays} 天`)
            .fontSize(12)
            .fontColor('#606872')
            .padding({ top: 4 });

          Row() {
            Button(this.progress.signedToday ? '已打卡' : '打卡')
              .type(ButtonType.Capsule)
              .backgroundColor(this.progress.signedToday ? '#C9CDD4' : '#12C79B')
              .fontColor('#FFFFFF')
              .enabled(!this.progress.signedToday)
              .onClick(() => this.onCheckIn())
              .width(120)
              .height(36);

            Blank().width(12);

            Button('更换好礼')
              .type(ButtonType.Normal)
              .backgroundColor('#FFFFFF')
              .fontColor('#292929')
              .borderRadius(18)
              .borderColor('#12C79B')
              .borderWidth(1)
              .onClick(() => this.onGiftTap())
              .width(120)
              .height(36);
          }
          .padding({ top: 16 });
        }
        .flex({ grow: 1 });

        Column() {
          Image($r('app.media.app_icon'))
            .width(72)
            .height(72)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)
            .margin({ top: 12 });

          Text('白拿好礼')
            .fontSize(12)
            .fontColor('#FFB000')
            .margin({ top: 4 });
        }
      }
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(20);

      Progress({ value: this.progress.percentage, total: 100 })
        .style({
          strokeWidth: 10,
          color: '#12C79B',
          backgroundColor: '#E6F9F2'
        })
        .width('100%')
        .margin({ top: 12 });
    }
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(24)
    .shadow({
      radius: 30,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 8
    });
  }
}
