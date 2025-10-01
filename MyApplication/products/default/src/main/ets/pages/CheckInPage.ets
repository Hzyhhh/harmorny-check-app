import router from '@ohos.router';
import prompt from '@ohos.promptAction';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { ProgressCard } from '../ui/ProgressCard';
import { AccelerateBanner } from '../ui/AccelerateBanner';
import { TaskListSection } from '../ui/TaskListSection';
import { TaskItem } from '../types'
import { GiftModel } from '../viewmodel/GiftModel';
import { TaskModel } from '../viewmodel/TaskModel';
import { ProgressModel } from '../viewmodel/ProgressModel';

const PREFS_NAME: string = 'checkin_local_cache';

@Entry
@Component
struct CheckInPage {
  @State private progressModel: ProgressModel = new ProgressModel();
  @State private giftModel: GiftModel = new GiftModel();
  @State private taskModel: TaskModel = new TaskModel();
  @State private loading: boolean = true;
  @State private lastSyncLabel: string = '';

  private async loadFromCache(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const prefs = await preferences.getPreferences(ctx, PREFS_NAME);
      const cachedProgress = prefs.getSync('progress', '');
      const cachedGift = prefs.getSync('gift', '');
      const cachedTasks = prefs.getSync('tasks', '');
      if (cachedProgress) {
        this.progressModel = ProgressModel.fromObject(JSON.parse(cachedProgress as string));
      }
      if (cachedGift) {
        this.giftModel = GiftModel.fromObject(JSON.parse(cachedGift as string));
      }
      if (cachedTasks) {
        this.taskModel = TaskModel.fromObject(JSON.parse(cachedTasks as string));
      }
    } catch (error) {
      console.warn(`[CheckInPage] Load cache failed: ${JSON.stringify(error)}`);
    }
  }

  private async persistToCache(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const prefs = await preferences.getPreferences(ctx, PREFS_NAME);
      prefs.put('progress', JSON.stringify(this.progressModel.toObject()));
      prefs.put('gift', JSON.stringify(this.giftModel.toObject()));
      prefs.put('tasks', JSON.stringify(this.taskModel.toObject()));
      prefs.flush();
    } catch (error) {
      console.warn(`[CheckInPage] Persist cache failed: ${JSON.stringify(error)}`);
    }
  }

  aboutToAppear(): void {
    this.initPage();
  }

  private async initPage(): Promise<void> {
    await this.loadFromCache();
    this.loading = false;
    this.fetchLatestData();
  }

  private async fetchLatestData(): Promise<void> {
    this.loading = true;
    try {
      // TODO: integrate Supabase services; currently using mocked data
      await this.progressModel.fetchRemote();
      await this.giftModel.fetchRemote();
      await this.taskModel.fetchRemote();
      await this.persistToCache();
      const now = new Date();
      this.lastSyncLabel = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')} 更新`;
    } catch (error) {
      prompt.showToast({ message: '加载失败，请检查网络', duration: 2000 });
      console.error(`[CheckInPage] Fetch data failed: ${JSON.stringify(error)}`);
    } finally {
      this.loading = false;
    }
  }

  private onCheckIn(): void {
    this.progressModel.handleCheckIn()
      .then(async () => {
        await this.persistToCache();
        prompt.showToast({ message: '打卡成功，坚持就是胜利！', duration: 2000 });
      })
      .catch((error: Error) => {
        prompt.showToast({ message: '打卡失败，请重试', duration: 2000 });
        console.error(`[CheckInPage] Check-in failed: ${JSON.stringify(error)}`);
      });
  }

  private navigateToGift(): void {
    router.pushUrl({ url: 'pages/GiftPage' });
  }

  private navigateToAccelerate(): void {
    router.pushUrl({ url: 'pages/AcceleratePage' });
  }

  private onTaskTapped(task: TaskItem): void {
    this.taskModel.handleTaskTap(task)
      .then(() => this.persistToCache())
      .catch((error: Error) => console.error(`[CheckInPage] Task tap failed: ${JSON.stringify(error)}`));
  }

  @Builder
  render(): void {
    Column() {
      if (this.loading) {
        Row() {
          Progress({ value: 50, total: 100 })
            .style({ strokeWidth: 4 })
            .width(48)
            .height(48);
        }
        .height('100%')
        .justifyContent(FlexAlign.Center);
      } else {
        Scroll() {
          Column({ space: 16 }) {
            ProgressCard({
              progress: this.progressModel.snapshot,
              onCheckIn: () => this.onCheckIn(),
              onGiftTap: () => this.navigateToGift()
            });

            AccelerateBanner({
              message: '换短周期商品 最快 1 天后白拿',
              buttonLabel: `$r('app.string.accelerate_cta')`,
              onTap: () => this.navigateToAccelerate()
            });

            TaskListSection({
              title: `${$r('app.string.today_tasks')} ${this.taskModel.completedCount}/${this.taskModel.totalCount}`,
              tasks: this.taskModel.tasks,
              onTaskTap: (task: TaskItem) => this.onTaskTapped(task)
            });

            if (this.lastSyncLabel) {
              Text(this.lastSyncLabel)
                .fontSize(12)
                .fontColor('#8C8C8C')
                .padding({ bottom: 32, left: 16, right: 16 });
            }
          }
          .width('100%')
          .padding({
            left: 16,
            right: 16,
            top: 12,
            bottom: 24
          })
          .backgroundColor('#F5F7FA');
        }
      }
    }
    .height('100%')
    .backgroundColor('#F5F7FA')
  }

  build() {
  }
}