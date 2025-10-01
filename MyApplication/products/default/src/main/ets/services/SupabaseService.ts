import http from '@ohos.net.http';
import { ProgressSnapshot } from '../viewmodel/ProgressModel';
import { SelectedGift } from '../viewmodel/GiftModel';
import {TaskItem} from '../types'

interface SupabaseConfig {
  url: string;
  apiKey: string;
  projectId: string;
}

const MOCK_TASKS: TaskItem[] = [
  {
    id: 'signin',
    title: '每日签到',
    subtitle: '点击签到按钮',
    icon: '',
    progressText: '1/1',
    completed: true,
    rewardText: '+1 天'
  },
  {
    id: 'invite_new',
    title: '邀请新用户来快手',
    subtitle: '新用户 (7/7) 个',
    icon: '',
    progressText: '7/7',
    completed: true,
    rewardText: '+700 加速点'
  },
  {
    id: 'watch_drama',
    title: '观看精彩短剧',
    subtitle: '看 30 分钟完成打卡',
    icon: '',
    progressText: '30/30 分钟',
    completed: true,
    rewardText: '+30 加速点'
  },
  {
    id: 'watch_video',
    title: '观看精彩视频',
    subtitle: '看 95 分钟完成打卡',
    icon: '',
    progressText: '95/95 分钟',
    completed: true,
    rewardText: '+95 加速点'
  },
  {
    id: 'invite_return',
    title: '邀请好友来快手',
    subtitle: '邀请 7 名 30 天未活用户',
    icon: '',
    progressText: '7/7',
    completed: true,
    rewardText: '+120 加速点'
  },
  {
    id: 'consume_content',
    title: '观看精彩内容',
    subtitle: '10/10 条',
    icon: '',
    progressText: '10/10',
    completed: true,
    rewardText: '+10 加速点'
  }
];

const MOCK_PROGRESS: ProgressSnapshot = {
  giftName: 'iPhone 16 PRO',
  daysPersisted: 364,
  targetDays: 365,
  remainingDays: 1,
  percentage: 99,
  signedToday: true
};

const MOCK_GIFT: SelectedGift = {
  id: 1,
  name: 'iPhone 16 PRO',
  targetDays: 365,
  image: ''
};

export class SupabaseService {
  private static instance: SupabaseService;
  private config: SupabaseConfig | null = null;
  private httpClient: http.HttpRequest = http.createHttp();

  private constructor() {}

  static getInstance(): SupabaseService {
    if (!SupabaseService.instance) {
      SupabaseService.instance = new SupabaseService();
    }
    return SupabaseService.instance;
  }

  init(config: SupabaseConfig): void {
    this.config = config;
  }

  async fetchProgress(): Promise<ProgressSnapshot> {
    if (!this.config) {
      console.warn('[SupabaseService] Config missing, falling back to mock progress');
      return MOCK_PROGRESS;
    }
    try {
      const response = await this.request('/rest/v1/rpc/get_progress_snapshot', http.RequestMethod.POST, {});
      return {
        giftName: response['gift_name'],
        daysPersisted: response['days_persisted'],
        targetDays: response['target_days'],
        remainingDays: response['remaining_days'],
        percentage: response['percentage'],
        signedToday: response['signed_today']
      };
    } catch (error) {
      console.error(`[SupabaseService] fetchProgress failed: ${JSON.stringify(error)}`);
      return MOCK_PROGRESS;
    }
  }

  async checkIn(): Promise<ProgressSnapshot> {
    if (!this.config) {
      const mock = { ...MOCK_PROGRESS };
      mock.signedToday = true;
      mock.daysPersisted = Math.min(mock.targetDays, mock.daysPersisted + 1);
      mock.remainingDays = Math.max(0, mock.targetDays - mock.daysPersisted);
      mock.percentage = Math.min(100, Math.round((mock.daysPersisted / mock.targetDays) * 100));
      return mock;
    }
    try {
      const response = await this.request('/rest/v1/rpc/check_in_today', http.RequestMethod.POST, {});
      return {
        giftName: response['gift_name'],
        daysPersisted: response['days_persisted'],
        targetDays: response['target_days'],
        remainingDays: response['remaining_days'],
        percentage: response['percentage'],
        signedToday: response['signed_today']
      };
    } catch (error) {
      console.error(`[SupabaseService] checkIn failed: ${JSON.stringify(error)}`);
      throw error;
    }
  }

  async fetchSelectedGift(): Promise<SelectedGift> {
    if (!this.config) {
      return MOCK_GIFT;
    }
    try {
      const response = await this.request('/rest/v1/user_gift_selection_view', http.RequestMethod.GET);
      const record = Array.isArray(response) ? response[0] : response;
      return {
        id: record['gift_id'],
        name: record['gift_name'],
        targetDays: record['target_days'],
        image: record['image']
      };
    } catch (error) {
      console.error(`[SupabaseService] fetchSelectedGift failed: ${JSON.stringify(error)}`);
      return MOCK_GIFT;
    }
  }

  async fetchTasks(): Promise<TaskItem[]> {
    if (!this.config) {
      return MOCK_TASKS;
    }
    try {
      const response = await this.request('/rest/v1/rpc/get_today_tasks', http.RequestMethod.POST, {});
      return (response as Array<Record<string, Object>>).map(item => ({
        id: item['task_key'] as string,
        title: item['title'] as string,
        subtitle: item['subtitle'] as string,
        icon: item['icon'] as string,
        progressText: item['progress_text'] as string,
        completed: item['completed'] as boolean,
        rewardText: item['reward_text'] as string
      }));
    } catch (error) {
      console.error(`[SupabaseService] fetchTasks failed: ${JSON.stringify(error)}`);
      return MOCK_TASKS;
    }
  }

  async startTask(taskId: string): Promise<TaskItem> {
    if (!this.config) {
      const fallback = MOCK_TASKS.find(task => task.id === taskId);
      if (!fallback) {
        return MOCK_TASKS[0];
      }
      return { ...fallback, completed: true };
    }
    try {
      const response = await this.request('/rest/v1/rpc/trigger_task', http.RequestMethod.POST, { task_key: taskId });
      return {
        id: response['task_key'],
        title: response['title'],
        subtitle: response['subtitle'],
        icon: response['icon'],
        progressText: response['progress_text'],
        completed: response['completed'],
        rewardText: response['reward_text']
      };
    } catch (error) {
      console.error(`[SupabaseService] startTask failed: ${JSON.stringify(error)}`);
      throw error;
    }
  }


  private async request(path: string, method: http.RequestMethod = http.RequestMethod.GET, body?: Record<string, Object>): Promise<any> {
    if (!this.config) {
      throw new Error('Supabase config not initialized');
    }
    const url = `${this.config.url}${path}`;
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      'apikey': this.config.apiKey,
      'Authorization': `Bearer ${this.config.apiKey}`
    };
    const options: http.HttpRequestOptions = {
      method: method,
      header: headers,
      readTimeout: 6000,
      connectTimeout: 6000,
      extraData: body ? JSON.stringify(body) : undefined
    };
    const response = await this.httpClient.request(url, options);
    if (response.responseCode >= 200 && response.responseCode < 300) {
      if (!response.result) {
        return {};
      }
      try {
        return JSON.parse(response.result as string);
      } catch (_error) {
        return response.result;
      }
    }
    throw new Error(`HTTP ${response.responseCode}: ${response.result}`);
  }
}
