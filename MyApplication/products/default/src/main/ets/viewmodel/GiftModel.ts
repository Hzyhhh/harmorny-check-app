import { SupabaseService } from '../services/SupabaseService';

export interface SelectedGift {
  id: number;
  name: string;
  targetDays: number;
  image: string;
}

export class GiftModel {
  selected: SelectedGift;
  private service: SupabaseService;

  constructor() {
    this.selected = {
      id: 1,
      name: 'iPhone 16 PRO',
      targetDays: 365,
      image: ''
    };
    this.service = SupabaseService.getInstance();
  }

  static fromObject(obj: Record<string, Object>): GiftModel {
    const model = new GiftModel();
    model.selected = {
      id: obj['id'] as number,
      name: obj['name'] as string,
      targetDays: obj['targetDays'] as number,
      image: obj['image'] as string
    };
    return model;
  }

  toObject(): Record<string, Object> {
    return { ...this.selected };
  }

  async fetchRemote(): Promise<void> {
    this.selected = await this.service.fetchSelectedGift();
  }
}
