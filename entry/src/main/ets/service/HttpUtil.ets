import { http } from '@kit.NetworkKit';
import { Constants } from '../common/Constants';

export class HttpResult {
  online: boolean = false;
  body: string = '';
}

export class HttpUtil {
  static async request(fileName: string, method: http.RequestMethod, body: string): Promise<HttpResult> {
    const client = http.createHttp();
    const result = new HttpResult();
    try {
      const response = await client.request(`${Constants.BASE_URL}/${fileName}`, {
        method: method,
        header: { 'Content-Type': 'application/json' },
        extraData: body,
        connectTimeout: Constants.TIMEOUT_MS,
        readTimeout: Constants.TIMEOUT_MS,
        expectDataType: http.HttpDataType.STRING
      });
      let text = '';
      if (typeof response.result === 'string') {
        text = response.result;
      }
      if (response.responseCode === 200 && text.indexOf('"code":0') >= 0) {
        result.online = true;
        result.body = text;
      }
    } catch (e) {
      result.online = false;
    } finally {
      client.destroy();
    }
    return result;
  }

  static async plain(url: string): Promise<string> {
    const client = http.createHttp();
    try {
      const response = await client.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: Constants.TIMEOUT_MS,
        readTimeout: Constants.TIMEOUT_MS,
        expectDataType: http.HttpDataType.STRING
      });
      if (response.responseCode === 200 && typeof response.result === 'string') {
        return response.result;
      }
    } catch (e) {
      return '';
    } finally {
      client.destroy();
    }
    return '';
  }
}
