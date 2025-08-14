import { StatusBar } from 'expo-status-bar';
import { Image, StyleSheet, Text, View } from 'react-native';
import {MyModuleView} from "./modules/my-module";

export default function App() {
  return (
    <View style={styles.container}>
      <Text>Open up App.js to start working on your app!</Text>
      <StatusBar style="auto" />
      <MyModuleView style={{width:300, height:300}}
      filterName='applySepiaTone'
        imageUri={'https://plus.unsplash.com/premium_photo-1693227521269-d90b70e3ee06'}
      />
      <Image source={require('./assets/In.jpg')} style={{width:300, height:300}}/>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#fff',
    alignItems: 'center',
    justifyContent: 'center',
  },
});
