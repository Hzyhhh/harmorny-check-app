import { SupabaseService } from '../services/SupabaseService';

export interface ProgressSnapshot {
  giftName: string;
  daysPersisted: number;
  targetDays: number;
  remainingDays: number;
  percentage: number;
  signedToday: boolean;
}

export class ProgressModel {
  snapshot: ProgressSnapshot;
  private service: SupabaseService;

  constructor() {
    this.snapshot = {
      giftName: 'iPhone 16 PRO',
      daysPersisted: 0,
      targetDays: 365,
      remainingDays: 365,
      percentage: 0,
      signedToday: false
    };
    this.service = SupabaseService.getInstance();
  }

  static fromObject(obj: Record<string, Object>): ProgressModel {
    const model = new ProgressModel();
    model.snapshot = {
      giftName: obj['giftName'] as string,
      daysPersisted: obj['daysPersisted'] as number,
      targetDays: obj['targetDays'] as number,
      remainingDays: obj['remainingDays'] as number,
      percentage: obj['percentage'] as number,
      signedToday: obj['signedToday'] as boolean
    };
    return model;
  }

  toObject(): Record<string, Object> {
    return { ...this.snapshot };
  }

  async fetchRemote(): Promise<void> {
    const response = await this.service.fetchProgress();
    this.snapshot = response;
  }

  async handleCheckIn(): Promise<void> {
    if (this.snapshot.signedToday) {
      return Promise.reject(new Error('已完成今日打卡'));
    }
    const result = await this.service.checkIn();
    this.snapshot = result;
  }
}
