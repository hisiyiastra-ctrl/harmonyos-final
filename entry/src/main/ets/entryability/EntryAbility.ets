import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { PactStore } from '../viewmodel/PactStore';
import { Store } from '../service/Store';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    PersistentStorage.persistProp('token', '');
    PersistentStorage.persistProp('userId', '');
    PersistentStorage.persistProp('schoolId', '');
    PersistentStorage.persistProp('schoolName', '');
    PersistentStorage.persistProp('nickname', '');
    PersistentStorage.persistProp('gender', '');
    PersistentStorage.persistProp('periodStart', 0);
    PersistentStorage.persistProp('periodEnd', 0);
    PersistentStorage.persistProp('blockSport', true);
    PersistentStorage.persistProp('stayActive', false);
    PersistentStorage.persistProp('proofUri', '');
    PersistentStorage.persistProp('schoolCity', '');
    AppStorage.setOrCreate('homeTab', 0);
    AppStorage.setOrCreate('dataVersion', 0);
    AppStorage.setOrCreate('pactStore', new PactStore());
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    Store.init(this.context).then(() => {
      windowStage.loadContent(this.firstPage());
    }).catch(() => {
      windowStage.loadContent('pages/LoginPage');
    });
  }

  private firstPage(): string {
    const token = AppStorage.get<string>('token');
    const schoolId = AppStorage.get<string>('schoolId');
    if (token !== undefined && schoolId !== undefined && token.length > 0 && schoolId.length > 0) {
      return 'pages/HomePage';
    }
    return 'pages/LoginPage';
  }
}
