#!/usr/bin/env python3
"""Genera Overload.xcodeproj (formato Xcode 16, carpetas sincronizadas).

Las carpetas Overload/, OverloadWidgets/, OverloadWatch/ y OverloadTests/ se sincronizan con el disco:
cualquier archivo añadido en ellas entra en su target sin tocar el proyecto. Solo hay que volver a
ejecutar este script si cambian los targets o los ajustes de compilación.
"""
import hashlib
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUNDLE = "app.overload.ios"


def oid(name):
    return hashlib.md5(name.encode()).hexdigest()[:24].upper()


def q(value):
    value = str(value)
    safe = value and all(c.isalnum() or c in "._/" for c in value)
    return value if safe else '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def settings_block(settings, indent="\t\t\t\t"):
    lines = []
    for key in sorted(settings):
        value = settings[key]
        if isinstance(value, list):
            lines.append(f"{indent}{key} = (")
            for item in value:
                lines.append(f"{indent}\t{q(item)},")
            lines.append(f"{indent});")
        else:
            lines.append(f"{indent}{key} = {q(value)};")
    return "\n".join(lines)


TARGETS = [
    {
        "name": "Overload", "folder": "Overload", "product": "Overload.app",
        "type": "com.apple.product-type.application", "explicit": "wrapper.application",
        "settings": {
            "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
            "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
            "CODE_SIGN_ENTITLEMENTS": "Config/Overload.entitlements",
            "GENERATE_INFOPLIST_FILE": "YES",
            "INFOPLIST_FILE": "Config/Overload-Info.plist",
            "INFOPLIST_KEY_CFBundleDisplayName": "OVERLOAD",
            "INFOPLIST_KEY_LSApplicationCategoryType": "public.app-category.healthcare-fitness",
            "INFOPLIST_KEY_UIApplicationSceneManifest_Generation": "YES",
            "INFOPLIST_KEY_UILaunchScreen_Generation": "YES",
            "INFOPLIST_KEY_UISupportedInterfaceOrientations": "UIInterfaceOrientationPortrait",
            "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
            "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE,
            "SDKROOT": "iphoneos",
            "SUPPORTED_PLATFORMS": "iphoneos iphonesimulator",
            "SUPPORTS_MACCATALYST": "NO",
            "TARGETED_DEVICE_FAMILY": "1",
        },
    },
    {
        "name": "OverloadWidgets", "folder": "OverloadWidgets", "product": "OverloadWidgets.appex",
        "type": "com.apple.product-type.app-extension", "explicit": "wrapper.app-extension",
        "settings": {
            "CODE_SIGN_ENTITLEMENTS": "Config/OverloadWidgets.entitlements",
            "GENERATE_INFOPLIST_FILE": "YES",
            "INFOPLIST_FILE": "Config/OverloadWidgets-Info.plist",
            "INFOPLIST_KEY_CFBundleDisplayName": "OVERLOAD",
            "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks", "@executable_path/../../Frameworks"],
            "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE + ".widgets",
            "SDKROOT": "iphoneos",
            "SKIP_INSTALL": "YES",
            "SUPPORTED_PLATFORMS": "iphoneos iphonesimulator",
            "TARGETED_DEVICE_FAMILY": "1",
        },
    },
    {
        "name": "OverloadWatch", "folder": "OverloadWatch", "product": "OverloadWatch.app",
        "type": "com.apple.product-type.application", "explicit": "wrapper.application",
        "settings": {
            "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
            "CODE_SIGN_ENTITLEMENTS": "Config/OverloadWatch.entitlements",
            "GENERATE_INFOPLIST_FILE": "YES",
            "INFOPLIST_FILE": "Config/OverloadWatch-Info.plist",
            "INFOPLIST_KEY_CFBundleDisplayName": "OVERLOAD",
            "INFOPLIST_KEY_UISupportedInterfaceOrientations": "UIInterfaceOrientationPortrait",
            "INFOPLIST_KEY_WKCompanionAppBundleIdentifier": BUNDLE,
            "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
            "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE + ".watchkitapp",
            "SDKROOT": "watchos",
            "SKIP_INSTALL": "YES",
            "SUPPORTED_PLATFORMS": "watchos watchsimulator",
            "TARGETED_DEVICE_FAMILY": "4",
            "WATCHOS_DEPLOYMENT_TARGET": "10.0",
        },
    },
    {
        "name": "OverloadTests", "folder": "OverloadTests", "product": "OverloadTests.xctest",
        "type": "com.apple.product-type.bundle.unit-test", "explicit": "wrapper.cfbundle",
        "settings": {
            "BUNDLE_LOADER": "$(TEST_HOST)",
            "GENERATE_INFOPLIST_FILE": "YES",
            "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE + ".tests",
            "SDKROOT": "iphoneos",
            "SUPPORTED_PLATFORMS": "iphoneos iphonesimulator",
            "TARGETED_DEVICE_FAMILY": "1",
            "TEST_HOST": "$(BUILT_PRODUCTS_DIR)/Overload.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Overload",
        },
    },
]

COMMON_TARGET = {
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "DEVELOPMENT_TEAM": "",
    "MARKETING_VERSION": "1.0",
    "PRODUCT_NAME": "$(TARGET_NAME)",
    "SWIFT_EMIT_LOC_STRINGS": "YES",
    "SWIFT_VERSION": "5.0",
}

PROJECT_COMMON = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "COPY_PHASE_STRIP": "NO",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu17",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
    "SWIFT_VERSION": "5.0",
}
PROJECT_DEBUG = dict(PROJECT_COMMON, **{
    "DEBUG_INFORMATION_FORMAT": "dwarf",
    "ENABLE_TESTABILITY": "YES",
    "GCC_OPTIMIZATION_LEVEL": "0",
    "ONLY_ACTIVE_ARCH": "YES",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS": "DEBUG $(inherited)",
    "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
})
PROJECT_RELEASE = dict(PROJECT_COMMON, **{
    "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
    "ENABLE_NS_ASSERTIONS": "NO",
    "SWIFT_COMPILATION_MODE": "wholemodule",
    "VALIDATE_PRODUCT": "YES",
})

CONFIG_FILES = [
    ("Overload-Info.plist", "text.plist.xml"), ("Overload.entitlements", "text.plist.entitlements"),
    ("OverloadWidgets-Info.plist", "text.plist.xml"), ("OverloadWidgets.entitlements", "text.plist.entitlements"),
    ("OverloadWatch-Info.plist", "text.plist.xml"), ("OverloadWatch.entitlements", "text.plist.entitlements"),
]

out = []
w = out.append
w("// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {\n\t};\n\tobjectVersion = 77;\n\tobjects = {\n")

# --- PBXBuildFile
w("/* Begin PBXBuildFile section */")
for t in TARGETS[:3]:
    n = t["name"]
    w(f"\t\t{oid('bf.kit.' + n)} /* OverloadKit in Frameworks */ = {{isa = PBXBuildFile; productRef = {oid('pkgprod.' + n)} /* OverloadKit */; }};")
w(f"\t\t{oid('bf.embed.widgets')} /* OverloadWidgets.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {oid('prod.OverloadWidgets')} /* OverloadWidgets.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};")
w(f"\t\t{oid('bf.embed.watch')} /* OverloadWatch.app in Embed Watch Content */ = {{isa = PBXBuildFile; fileRef = {oid('prod.OverloadWatch')} /* OverloadWatch.app */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};")
w("/* End PBXBuildFile section */\n")

# --- PBXContainerItemProxy
w("/* Begin PBXContainerItemProxy section */")
PROXIES = [("widgets", "OverloadWidgets"), ("watch", "OverloadWatch"), ("tests", "Overload")]
for key, target in PROXIES:
    w(f"\t\t{oid('proxy.' + key)} /* PBXContainerItemProxy */ = {{\n\t\t\tisa = PBXContainerItemProxy;\n\t\t\tcontainerPortal = {oid('project')} /* Project object */;\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = {oid('target.' + target)};\n\t\t\tremoteInfo = {target};\n\t\t}};")
w("/* End PBXContainerItemProxy section */\n")

# --- PBXCopyFilesBuildPhase
w("/* Begin PBXCopyFilesBuildPhase section */")
w(f"\t\t{oid('phase.embed.ext')} /* Embed Foundation Extensions */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"\";\n\t\t\tdstSubfolderSpec = 13;\n\t\t\tfiles = (\n\t\t\t\t{oid('bf.embed.widgets')} /* OverloadWidgets.appex in Embed Foundation Extensions */,\n\t\t\t);\n\t\t\tname = \"Embed Foundation Extensions\";\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w(f"\t\t{oid('phase.embed.watch')} /* Embed Watch Content */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"$(CONTENTS_FOLDER_PATH)/Watch\";\n\t\t\tdstSubfolderSpec = 16;\n\t\t\tfiles = (\n\t\t\t\t{oid('bf.embed.watch')} /* OverloadWatch.app in Embed Watch Content */,\n\t\t\t);\n\t\t\tname = \"Embed Watch Content\";\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXCopyFilesBuildPhase section */\n")

# --- PBXFileReference
w("/* Begin PBXFileReference section */")
for t in TARGETS:
    w(f"\t\t{oid('prod.' + t['name'])} /* {t['product']} */ = {{isa = PBXFileReference; explicitFileType = {q(t['explicit'])}; includeInIndex = 0; path = {q(t['product'])}; sourceTree = BUILT_PRODUCTS_DIR; }};")
for name, kind in CONFIG_FILES:
    w(f"\t\t{oid('cfg.' + name)} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {kind}; path = {q(name)}; sourceTree = \"<group>\"; }};")
w(f"\t\t{oid('ref.kit')} /* OverloadKit */ = {{isa = PBXFileReference; lastKnownFileType = wrapper; name = OverloadKit; path = Packages/OverloadKit; sourceTree = \"<group>\"; }};")
w("/* End PBXFileReference section */\n")

# --- Synchronized groups
w("/* Begin PBXFileSystemSynchronizedRootGroup section */")
for t in TARGETS:
    w(f"\t\t{oid('sync.' + t['name'])} /* {t['folder']} */ = {{\n\t\t\tisa = PBXFileSystemSynchronizedRootGroup;\n\t\t\tpath = {t['folder']};\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
w("/* End PBXFileSystemSynchronizedRootGroup section */\n")

# --- Frameworks phases
w("/* Begin PBXFrameworksBuildPhase section */")
for t in TARGETS:
    n = t["name"]
    files = f"\n\t\t\t\t{oid('bf.kit.' + n)} /* OverloadKit in Frameworks */," if n != "OverloadTests" else ""
    w(f"\t\t{oid('phase.fw.' + n)} /* Frameworks */ = {{\n\t\t\tisa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ({files}\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXFrameworksBuildPhase section */\n")

# --- Groups
w("/* Begin PBXGroup section */")
children = "".join(f"\n\t\t\t\t{oid('sync.' + t['name'])} /* {t['folder']} */," for t in TARGETS)
w(f"\t\t{oid('group.main')} = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ({children}\n\t\t\t\t{oid('group.config')} /* Config */,\n\t\t\t\t{oid('ref.kit')} /* OverloadKit */,\n\t\t\t\t{oid('group.products')} /* Products */,\n\t\t\t);\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
products = "".join(f"\n\t\t\t\t{oid('prod.' + t['name'])} /* {t['product']} */," for t in TARGETS)
w(f"\t\t{oid('group.products')} /* Products */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ({products}\n\t\t\t);\n\t\t\tname = Products;\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
configs = "".join(f"\n\t\t\t\t{oid('cfg.' + name)} /* {name} */," for name, _ in CONFIG_FILES)
w(f"\t\t{oid('group.config')} /* Config */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ({configs}\n\t\t\t);\n\t\t\tpath = Config;\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
w("/* End PBXGroup section */\n")

# --- Native targets
w("/* Begin PBXNativeTarget section */")
for t in TARGETS:
    n = t["name"]
    phases = [f"{oid('phase.src.' + n)} /* Sources */", f"{oid('phase.fw.' + n)} /* Frameworks */", f"{oid('phase.res.' + n)} /* Resources */"]
    deps = []
    if n == "Overload":
        phases += [f"{oid('phase.embed.ext')} /* Embed Foundation Extensions */", f"{oid('phase.embed.watch')} /* Embed Watch Content */"]
        deps = [oid("dep.widgets"), oid("dep.watch")]
    if n == "OverloadTests":
        deps = [oid("dep.tests")]
    phase_text = "".join(f"\n\t\t\t\t{p}," for p in phases)
    dep_text = "".join(f"\n\t\t\t\t{d} /* PBXTargetDependency */," for d in deps)
    pkg = f"\n\t\t\t\t{oid('pkgprod.' + n)} /* OverloadKit */," if n != "OverloadTests" else ""
    w(f"\t\t{oid('target.' + n)} /* {n} */ = {{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = {oid('cfglist.' + n)} /* Build configuration list for PBXNativeTarget \"{n}\" */;\n\t\t\tbuildPhases = ({phase_text}\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = ({dep_text}\n\t\t\t);\n\t\t\tfileSystemSynchronizedGroups = (\n\t\t\t\t{oid('sync.' + n)} /* {t['folder']} */,\n\t\t\t);\n\t\t\tname = {n};\n\t\t\tpackageProductDependencies = ({pkg}\n\t\t\t);\n\t\t\tproductName = {n};\n\t\t\tproductReference = {oid('prod.' + n)} /* {t['product']} */;\n\t\t\tproductType = {q(t['type'])};\n\t\t}};")
w("/* End PBXNativeTarget section */\n")

# --- Project
w("/* Begin PBXProject section */")
attrs = "".join(
    f"\n\t\t\t\t\t{oid('target.' + t['name'])} = {{\n\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;" +
    (f"\n\t\t\t\t\t\tTestTargetID = {oid('target.Overload')};" if t["name"] == "OverloadTests" else "") +
    "\n\t\t\t\t\t};" for t in TARGETS)
targets = "".join(f"\n\t\t\t\t{oid('target.' + t['name'])} /* {t['name']} */," for t in TARGETS)
w(f"\t\t{oid('project')} /* Project object */ = {{\n\t\t\tisa = PBXProject;\n\t\t\tattributes = {{\n\t\t\t\tBuildIndependentTargetsInParallel = 1;\n\t\t\t\tLastSwiftUpdateCheck = 1600;\n\t\t\t\tLastUpgradeCheck = 1600;\n\t\t\t\tTargetAttributes = {{{attrs}\n\t\t\t\t}};\n\t\t\t}};\n\t\t\tbuildConfigurationList = {oid('cfglist.project')} /* Build configuration list for PBXProject \"Overload\" */;\n\t\t\tdevelopmentRegion = es;\n\t\t\thasScannedForEncodings = 0;\n\t\t\tknownRegions = (\n\t\t\t\tes,\n\t\t\t\ten,\n\t\t\t\tBase,\n\t\t\t);\n\t\t\tmainGroup = {oid('group.main')};\n\t\t\tminimizedProjectReferenceProxies = 1;\n\t\t\tpackageReferences = (\n\t\t\t\t{oid('pkgref')} /* XCLocalSwiftPackageReference \"Packages/OverloadKit\" */,\n\t\t\t);\n\t\t\tpreferredProjectObjectVersion = 77;\n\t\t\tproductRefGroup = {oid('group.products')} /* Products */;\n\t\t\tprojectDirPath = \"\";\n\t\t\tprojectRoot = \"\";\n\t\t\ttargets = ({targets}\n\t\t\t);\n\t\t}};")
w("/* End PBXProject section */\n")

# --- Resources / Sources phases
for section, key in (("PBXResourcesBuildPhase", "res"), ("PBXSourcesBuildPhase", "src")):
    label = "Resources" if key == "res" else "Sources"
    w(f"/* Begin {section} section */")
    for t in TARGETS:
        w(f"\t\t{oid('phase.' + key + '.' + t['name'])} /* {label} */ = {{\n\t\t\tisa = {section};\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
    w(f"/* End {section} section */\n")

# --- Target dependencies
w("/* Begin PBXTargetDependency section */")
for key, target in PROXIES:
    w(f"\t\t{oid('dep.' + key)} /* PBXTargetDependency */ = {{\n\t\t\tisa = PBXTargetDependency;\n\t\t\ttarget = {oid('target.' + target)} /* {target} */;\n\t\t\ttargetProxy = {oid('proxy.' + key)} /* PBXContainerItemProxy */;\n\t\t}};")
w("/* End PBXTargetDependency section */\n")

# --- Build configurations
w("/* Begin XCBuildConfiguration section */")
for cfg, base in (("Debug", PROJECT_DEBUG), ("Release", PROJECT_RELEASE)):
    w(f"\t\t{oid('cfg.project.' + cfg)} /* {cfg} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(base)}\n\t\t\t}};\n\t\t\tname = {cfg};\n\t\t}};")
for t in TARGETS:
    merged = dict(COMMON_TARGET, **t["settings"])
    for cfg in ("Debug", "Release"):
        w(f"\t\t{oid('cfg.' + t['name'] + '.' + cfg)} /* {cfg} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(merged)}\n\t\t\t}};\n\t\t\tname = {cfg};\n\t\t}};")
w("/* End XCBuildConfiguration section */\n")

w("/* Begin XCConfigurationList section */")
for owner, kind, name in [("project", "PBXProject", "Overload")] + [(t["name"], "PBXNativeTarget", t["name"]) for t in TARGETS]:
    w(f"\t\t{oid('cfglist.' + owner)} /* Build configuration list for {kind} \"{name}\" */ = {{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n\t\t\t\t{oid('cfg.' + owner + '.Debug')} /* Debug */,\n\t\t\t\t{oid('cfg.' + owner + '.Release')} /* Release */,\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}};")
w("/* End XCConfigurationList section */\n")

w("/* Begin XCLocalSwiftPackageReference section */")
w(f"\t\t{oid('pkgref')} /* XCLocalSwiftPackageReference \"Packages/OverloadKit\" */ = {{\n\t\t\tisa = XCLocalSwiftPackageReference;\n\t\t\trelativePath = Packages/OverloadKit;\n\t\t}};")
w("/* End XCLocalSwiftPackageReference section */\n")

w("/* Begin XCSwiftPackageProductDependency section */")
for t in TARGETS[:3]:
    w(f"\t\t{oid('pkgprod.' + t['name'])} /* OverloadKit */ = {{\n\t\t\tisa = XCSwiftPackageProductDependency;\n\t\t\tproductName = OverloadKit;\n\t\t}};")
w("/* End XCSwiftPackageProductDependency section */")

w(f"\t}};\n\trootObject = {oid('project')} /* Project object */;\n}}")

proj = os.path.join(ROOT, "Overload.xcodeproj")
os.makedirs(os.path.join(proj, "xcshareddata", "xcschemes"), exist_ok=True)
with open(os.path.join(proj, "project.pbxproj"), "w") as handle:
    handle.write("\n".join(out) + "\n")


def buildable(name, product):
    return (f'<BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{oid("target." + name)}" '
            f'BuildableName = "{product}" BlueprintName = "{name}" ReferencedContainer = "container:Overload.xcodeproj"></BuildableReference>')


scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "1600" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            {buildable("Overload", "Overload.app")}
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference skipped = "NO">
            {buildable("OverloadTests", "OverloadTests.xctest")}
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         {buildable("Overload", "Overload.app")}
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         {buildable("Overload", "Overload.app")}
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug"></AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES"></ArchiveAction>
</Scheme>
'''
with open(os.path.join(proj, "xcshareddata", "xcschemes", "Overload.xcscheme"), "w") as handle:
    handle.write(scheme)
print("Overload.xcodeproj generado")
