import { promptAction } from '@kit.ArkUI';

export function showToast(message: ResourceStr): void {
  promptAction.showToast({
    message: message,
    duration: 2500
  });
}
