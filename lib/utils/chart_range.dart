enum ChartRange { oneDay, oneWeek, oneMonth, threeMonth, sixMonth, ytd, oneYear }

extension ChartRangeX on ChartRange {
  String get label {
    switch (this) {
      case ChartRange.oneDay:
        return '1D';
      case ChartRange.oneWeek:
        return '1W';
      case ChartRange.oneMonth:
        return '1M';
      case ChartRange.threeMonth:
        return '3M';
      case ChartRange.sixMonth:
        return '6M';
      case ChartRange.ytd:
        return 'YTD';
      case ChartRange.oneYear:
        return '1Y';
    }
  }

  String get interval {
    switch (this) {
      case ChartRange.oneDay:
        return '5min';
      case ChartRange.oneWeek:
        return '1h';
      case ChartRange.oneMonth:
      case ChartRange.threeMonth:
      case ChartRange.sixMonth:
      case ChartRange.ytd:
      case ChartRange.oneYear:
        return '1day';
    }
  }

  int get outputSize {
    switch (this) {
      case ChartRange.oneDay:
        return 78;
      case ChartRange.oneWeek:
        return 35;
      case ChartRange.oneMonth:
        return 30;
      case ChartRange.threeMonth:
        return 90;
      case ChartRange.sixMonth:
        return 180;
      case ChartRange.ytd:
        return 250;
      case ChartRange.oneYear:
        return 365;
    }
  }
}
