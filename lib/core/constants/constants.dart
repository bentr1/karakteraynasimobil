import 'dart:io' show Platform;

const String baseUrl = 'https://api.nazlihw.com/api';

final String rewardedAdUnitIdAndroid = Platform.isAndroid
    ? 'ca-app-pub-3940256099942544/5224354917' // Test ID
    : 'ca-app-pub-3940256099942544/1712485313'; // Test ID

final String rewardedAdUnitIdIOS = Platform.isIOS
    ? 'ca-app-pub-3940256099942544/1712485313' // Test ID
    : 'ca-app-pub-3940256099942544/5224354917'; // Test ID