import { SupabaseService } from '../services/SupabaseService';
import { TaskItem } from '../ui/TaskListSection';

export class TaskModel {
  tasks: TaskItem[] = [];
  private service: SupabaseService;

  constructor() {
    this.service = SupabaseService.getInstance();
    this.tasks = [];
  }

  static fromObject(obj: Record<string, Object>): TaskModel {
    const model = new TaskModel();
    const list = obj['tasks'] as TaskItem[];
    model.tasks = list ?? [];
    return model;
  }

  toObject(): Record<string, Object> {
    return { tasks: this.tasks };
  }

  get completedCount(): number {
    return this.tasks.filter(task => task.completed).length;
  }

  get totalCount(): number {
    return this.tasks.length;
  }

  async fetchRemote(): Promise<void> {
    this.tasks = await this.service.fetchTasks();
  }

  async handleTaskTap(task: TaskItem): Promise<void> {
    if (task.completed) {
      return;
    }
    const updatedTask = await this.service.startTask(task.id);
    const index = this.tasks.findIndex(item => item.id === task.id);
    if (index >= 0) {
      this.tasks[index] = updatedTask;
    }
  }
}
