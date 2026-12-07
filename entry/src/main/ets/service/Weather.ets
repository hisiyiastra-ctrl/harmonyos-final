import { HttpUtil } from './HttpUtil';

interface GeoRow {
  latitude: number;
  longitude: number;
}

interface GeoEnvelope {
  results: GeoRow[];
}

interface CurrentWeather {
  temperature_2m: number;
  weather_code: number;
}

interface ForecastEnvelope {
  current: CurrentWeather;
}

export class WeatherNow {
  temp: number = 0;
  code: number = -1;
  label: string = '';
  tip: string = '';
  ok: boolean = false;
}

export class WeatherBook {
  static async load(city: string): Promise<WeatherNow> {
    const now = new WeatherNow();
    const spot = await WeatherBook.locate(city);
    if (spot.length < 2) {
      now.tip = '天气暂时没取到，稍后再看一眼';
      return now;
    }
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${spot[0]}&longitude=${spot[1]}&current=temperature_2m,weather_code&timezone=Asia%2FShanghai`;
    const text = await HttpUtil.plain(url);
    if (text.length === 0) {
      now.tip = '天气暂时没取到，稍后再看一眼';
      return now;
    }
    try {
      const env = JSON.parse(text) as ForecastEnvelope;
      now.temp = Math.round(env.current.temperature_2m);
      now.code = env.current.weather_code;
      now.label = WeatherBook.label(now.code);
      now.tip = WeatherBook.tip(now.code);
      now.ok = true;
    } catch (e) {
      now.tip = '天气暂时没取到，稍后再看一眼';
    }
    return now;
  }

  static label(code: number): string {
    if (code === 0) {
      return '晴';
    }
    if (code === 1) {
      return '大部晴朗';
    }
    if (code === 2) {
      return '多云';
    }
    if (code === 3) {
      return '阴';
    }
    if (code === 45 || code === 48) {
      return '雾';
    }
    if (code >= 51 && code <= 57) {
      return '毛毛雨';
    }
    if (code >= 61 && code <= 67) {
      return '下雨';
    }
    if (code >= 71 && code <= 77) {
      return '下雪';
    }
    if (code >= 80 && code <= 82) {
      return '阵雨';
    }
    if (code === 85 || code === 86) {
      return '阵雪';
    }
    if (code === 95) {
      return '雷雨';
    }
    if (code === 96 || code === 99) {
      return '雷雨冰雹';
    }
    return '天气';
  }

  static tip(code: number): string {
    if (code === 0 || code === 1) {
      return '光线正好，靠窗的位子留给专业课';
    }
    if (code === 2) {
      return '多云不晒，现在出门刚好';
    }
    if (code === 3) {
      return '天色发暗，灯打开再看书';
    }
    if (code === 45 || code === 48) {
      return '有雾，早起那局别赶';
    }
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return '记得带伞，剧烈运动先改到室内';
    }
    if ((code >= 71 && code <= 77) || code === 85 || code === 86) {
      return '路滑，出门慢一点';
    }
    if (code >= 95) {
      return '雷雨别在空旷处停留，运动先停';
    }
    return '出门前再看一眼天空';
  }

  static kind(code: number): string {
    if (code < 0) {
      return 'wait';
    }
    if (code <= 1) {
      return 'sun';
    }
    if (code === 2 || code === 3) {
      return 'cloud';
    }
    if (code === 45 || code === 48) {
      return 'fog';
    }
    if (code >= 95) {
      return 'storm';
    }
    if ((code >= 71 && code <= 77) || code === 85 || code === 86) {
      return 'snow';
    }
    if (code >= 51) {
      return 'rain';
    }
    return 'cloud';
  }

  private static async locate(city: string): Promise<number[]> {
    const known = WeatherBook.known(city);
    if (known.length === 2) {
      return known;
    }
    const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(city)}&count=1&language=zh&format=json`;
    const text = await HttpUtil.plain(url);
    if (text.length === 0) {
      return [];
    }
    try {
      const env = JSON.parse(text) as GeoEnvelope;
      if (env.results !== undefined && env.results.length > 0) {
        const row = env.results[0];
        const pair: number[] = [];
        pair.push(row.latitude);
        pair.push(row.longitude);
        return pair;
      }
    } catch (e) {
      return [];
    }
    return [];
  }

  private static known(city: string): number[] {
    const pair: number[] = [];
    if (city.indexOf('日照') >= 0) {
      pair.push(35.42);
      pair.push(119.53);
    } else if (city.indexOf('青岛') >= 0) {
      pair.push(36.07);
      pair.push(120.38);
    } else if (city.indexOf('潍坊') >= 0) {
      pair.push(36.71);
      pair.push(119.16);
    } else if (city.indexOf('济南') >= 0) {
      pair.push(36.65);
      pair.push(117.12);
    } else if (city.indexOf('北京') >= 0) {
      pair.push(39.90);
      pair.push(116.41);
    } else if (city.indexOf('上海') >= 0) {
      pair.push(31.23);
      pair.push(121.47);
    }
    return pair;
  }
}
