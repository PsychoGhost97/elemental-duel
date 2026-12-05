const fs = require('fs');

if (process.env.ED_RELEASE_BUILD !== 'true') {
  console.log('Development build selected; production configuration was not applied.');
  process.exit(0);
}

const gradlePath = 'android-app/app/build.gradle';
const manifestPath = 'android-app/app/src/main/AndroidManifest.xml';
let gradle = fs.readFileSync(gradlePath, 'utf8');
let manifest = fs.readFileSync(manifestPath, 'utf8');

function replaceExactlyOnce(source, from, to, label) {
  const count = source.split(from).length - 1;
  if (count !== 1) throw new Error(label + ': expected exactly one match, found ' + count);
  return source.replace(from, to);
}

gradle = replaceExactlyOnce(gradle,
  "applicationId 'com.elementalduel.app.combatdev2'",
  "applicationId 'com.elementalduel.app'",
  'production application ID');
gradle = replaceExactlyOnce(gradle, 'versionCode 2', 'versionCode 3', 'production version code');
gradle = replaceExactlyOnce(gradle,
  "versionName '1.0.2-combat-dev2'",
  "versionName '1.0.2'",
  'production version name');

const signingBlock = `
    signingConfigs {
        release {
            storeType 'PKCS12'
            storeFile file(System.getenv('ANDROID_KEYSTORE_PATH'))
            storePassword System.getenv('ANDROID_KEYSTORE_PASSWORD')
            keyAlias System.getenv('ANDROID_KEY_ALIAS')
            keyPassword System.getenv('ANDROID_KEY_PASSWORD')
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled false
        }
    }
`;
const finalBrace = gradle.lastIndexOf('}');
if (finalBrace < 0 || gradle.includes('signingConfigs')) {
  throw new Error('Unexpected Gradle structure; refusing to apply signing configuration.');
}
gradle = gradle.slice(0, finalBrace) + signingBlock + gradle.slice(finalBrace);

manifest = replaceExactlyOnce(manifest,
  'android:label="Elemental Duel Dev"',
  'android:label="Elemental Duel"',
  'production app label');

fs.writeFileSync(gradlePath, gradle);
fs.writeFileSync(manifestPath, manifest);
console.log('Production identity and release signing configuration applied.');
