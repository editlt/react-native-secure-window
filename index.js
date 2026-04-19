import React, { useEffect } from 'react';
import {
  NativeModules,
  Platform,
  View,
  requireNativeComponent,
} from 'react-native';

const SecureWindowNativeView =
  Platform.OS === 'ios'
    ? requireNativeComponent('RNSecureWindowView')
    : View;

export function SecureWindow(props) {
  useEffect(() => {
    if (Platform.OS !== 'android') return;
    const mod = NativeModules.RNSecureWindow;
    if (!mod) return;
    mod.enable();
    return () => {
      mod.disable();
    };
  }, []);

  return <SecureWindowNativeView {...props} />;
}

export default SecureWindow;
