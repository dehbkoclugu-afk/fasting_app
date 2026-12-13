"""Reject archives missing the iOS 27 scene or its Flutter entry points."""
import plistlib
import sys
from zipfile import ZipFile


def check(path):
    with ZipFile(path) as archive:
        root = "Payload/Runner.app/"
        info = plistlib.loads(archive.read(root + "Info.plist"))
        print(info["CFBundleIdentifier"], info["CFBundleShortVersionString"],
              info["CFBundleVersion"], info["DTSDKName"])
        configs = info.get("UIApplicationSceneManifest", {}).get("UISceneConfigurations", {})
        scenes = configs.get("UIWindowSceneSessionRoleApplication", [])
        if not any(s.get("UISceneClassName") == "UIWindowScene"
                   and s.get("UISceneDelegateClassName") == "FlutterSceneDelegate"
                   and s.get("UISceneStoryboardFile") == "Main" for s in scenes):
            sys.exit("Missing Flutter window scene for iOS 27")
        if not any(p.startswith(root + "Base.lproj/Main.storyboardc/") for p in archive.namelist()):
            sys.exit("Missing compiled Main storyboard")
        engine = archive.read(root + "Frameworks/Flutter.framework/Flutter")
        if b"FlutterSceneDelegate" not in engine:
            sys.exit("Flutter engine lacks scene support")
        print("Flutter scene and storyboard verified")


if __name__ == "__main__":
    check(sys.argv[1])
