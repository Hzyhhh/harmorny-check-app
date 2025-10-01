import AbilityStage from '@ohos.app.ability.StageAbility';
import window from '@ohos.window';
import { AppConfig } from '../config/AppConfig';

export default class MainAbility extends AbilityStage {
  onCreate(): void {
    console.info('[MainAbility] onCreate');
    AppConfig.initialize();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.info('[MainAbility] Window stage created');
    windowStage.loadContent('pages/CheckInPage', (err) => {
      if (err.code) {
        console.error(`[MainAbility] Failed to load content. Code: ${err.code}, message: ${err.message}`);
      }
    });
  }

  onWindowStageDestroy(): void {
    console.info('[MainAbility] Window stage destroyed');
  }

  onDestroy(): void {
    console.info('[MainAbility] onDestroy');
  }
}
