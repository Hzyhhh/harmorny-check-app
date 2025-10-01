export interface TaskItem {
  id: string;
  title: string;
  subtitle: string;
  icon: string;
  progressText: string;
  completed: boolean;
  rewardText: string;
}

export interface TaskListSectionProps {
  title: string;
  tasks: TaskItem[];
  onTaskTap: (task: TaskItem) => void;
}

@Component
export struct TaskListSection {
  private title: string;
  private tasks: TaskItem[];
  private onTaskTap: (task: TaskItem) => void;

  build() {
    Column({ space: 12 }) {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#292929');

      ForEach(this.tasks, (task: TaskItem) => {
        TaskRow({ task: task, onTap: this.onTaskTap });
      }, (task: TaskItem) => task.id);
    }
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(24)
    .shadow({ radius: 24, color: '#12000000', offsetX: 0, offsetY: 4 });
  }
}

interface TaskRowProps {
  task: TaskItem;
  onTap: (task: TaskItem) => void;
}

@Component
struct TaskRow {
  private task: TaskItem;
  private onTap: (task: TaskItem) => void;

  build() {
    Row() {
      Row() {
        Image(this.task.icon || $r('app.media.app_icon'))
          .width(44)
          .height(44)
          .borderRadius(16)
          .objectFit(ImageFit.Cover);
      }
      .width(56);

      Column({ space: 4 }) {
        Text(this.task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#292929');

        Text(this.task.subtitle)
          .fontSize(12)
          .fontColor('#707070');

        Text(`奖励：${this.task.rewardText}`)
          .fontSize(12)
          .fontColor('#12C79B');
      }
      .flex({ grow: 1 });

      Column({ space: 6 }) {
        Text(this.task.progressText)
          .fontSize(12)
          .fontColor('#707070');

        Button(this.task.completed ? '已完成' : '去完成')
          .type(ButtonType.Capsule)
          .width(84)
          .height(32)
          .enabled(!this.task.completed)
          .backgroundColor(this.task.completed ? '#D6D9DE' : '#FFB000')
          .fontColor('#FFFFFF')
          .onClick(() => this.onTap(this.task));
      }
    }
    .padding(12)
    .backgroundColor('#FDFDFE')
    .borderRadius(20);
  }
}
