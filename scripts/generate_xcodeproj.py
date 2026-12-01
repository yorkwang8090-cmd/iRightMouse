#!/usr/bin/env python3
import os
import uuid

def generate_id():
    return uuid.uuid4().hex[:24].upper()

def main():
    base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    xcode_proj_dir = os.path.join(base_dir, "iRightMouse.xcodeproj")
    os.makedirs(xcode_proj_dir, exist_ok=True)
    shared_data_dir = os.path.join(xcode_proj_dir, "xcshareddata", "xcschemes")
    os.makedirs(shared_data_dir, exist_ok=True)
    
    # Collect files
    core_files = [
        "Sources/iRightMouseCore/Constants/AppConstants.swift",
        "Sources/iRightMouseCore/Models/MenuItemConfig.swift",
        "Sources/iRightMouseCore/Models/TemplateModel.swift",
        "Sources/iRightMouseCore/Models/QuickAccessModel.swift",
        "Sources/iRightMouseCore/Storage/ConfigStorage.swift",
        "Sources/iRightMouseCore/Storage/TemplateStorage.swift",
        "Sources/iRightMouseCore/Utils/ClipboardHelper.swift",
        "Sources/iRightMouseCore/Utils/AppDiscovery.swift",
        "Sources/iRightMouseCore/Utils/ShellHelper.swift",
        "Sources/iRightMouseCore/Actions/ActionExecutor.swift",
    ]
    
    app_files = [
        "iRightMouseApp/App/iRightMouseApp.swift",
        "iRightMouseApp/App/AppDelegate.swift",
        "iRightMouseApp/ViewModels/SettingsViewModel.swift",
        "iRightMouseApp/Views/SettingsView.swift",
        "iRightMouseApp/Views/MenuItemsView.swift",
        "iRightMouseApp/Views/TemplatesManagerView.swift",
        "iRightMouseApp/Views/QuickAccessView.swift",
        "iRightMouseApp/Views/PermissionGuideView.swift",
        "iRightMouseApp/Info.plist",
        "iRightMouseApp/iRightMouseApp.entitlements",
    ]
    
    ext_files = [
        "iRightMouseExtension/FinderSync.swift",
        "iRightMouseExtension/Info.plist",
        "iRightMouseExtension/iRightMouseExtension.entitlements",
    ]
    
    test_files = [
        "Tests/iRightMouseCoreTests/ActionExecutorTests.swift",
        "Tests/iRightMouseCoreTests/ConfigStorageTests.swift",
        "Tests/iRightMouseCoreTests/TemplateStorageTests.swift",
    ]
    
    file_refs = {}
    build_files = {}
    
    all_files = core_files + app_files + ext_files + test_files + ["Package.swift", "README.md"]
    for f in all_files:
        fid = generate_id()
        file_refs[f] = fid
        if f.endswith(".swift"):
            bid = generate_id()
            build_files[f] = bid

    # Build phases IDs
    core_sources_phase = generate_id()
    app_sources_phase = generate_id()
    ext_sources_phase = generate_id()
    test_sources_phase = generate_id()
    
    app_frameworks_phase = generate_id()
    ext_frameworks_phase = generate_id()
    test_frameworks_phase = generate_id()
    app_embed_extensions_phase = generate_id()
    
    core_target_id = generate_id()
    app_target_id = generate_id()
    ext_target_id = generate_id()
    test_target_id = generate_id()
    
    core_product_ref = generate_id()
    app_product_ref = generate_id()
    ext_product_ref = generate_id()
    test_product_ref = generate_id()
    
    core_build_file_in_app = generate_id()
    core_build_file_in_ext = generate_id()
    core_build_file_in_test = generate_id()
    ext_build_file_in_app = generate_id()
    
    core_target_dep_app = generate_id()
    core_container_proxy_app = generate_id()
    
    core_target_dep_ext = generate_id()
    core_container_proxy_ext = generate_id()

    ext_target_dep_app = generate_id()
    ext_container_proxy_app = generate_id()
    
    core_target_dep_test = generate_id()
    core_container_proxy_test = generate_id()
    
    project_id = generate_id()
    main_group_id = generate_id()
    products_group_id = generate_id()
    
    core_group_id = generate_id()
    app_group_id = generate_id()
    ext_group_id = generate_id()
    test_group_id = generate_id()
    
    # Config IDs
    proj_conf_debug = generate_id()
    proj_conf_release = generate_id()
    proj_conf_list = generate_id()
    
    core_conf_debug = generate_id()
    core_conf_release = generate_id()
    core_conf_list = generate_id()
    
    app_conf_debug = generate_id()
    app_conf_release = generate_id()
    app_conf_list = generate_id()
    
    ext_conf_debug = generate_id()
    ext_conf_release = generate_id()
    ext_conf_list = generate_id()
    
    test_conf_debug = generate_id()
    test_conf_release = generate_id()
    test_conf_list = generate_id()
    
    pbx = []
    pbx.append("// !$*UTF8*$!")
    pbx.append("{")
    pbx.append("\tarchiveVersion = 1;")
    pbx.append("\tclasses = {")
    pbx.append("\t};")
    pbx.append("\tobjectVersion = 56;")
    pbx.append("\tobjects = {")
    
    # PBXBuildFile
    pbx.append("/* Begin PBXBuildFile section */")
    for f, bid in build_files.items():
        fid = file_refs[f]
        name = os.path.basename(f)
        pbx.append(f"\t\t{bid} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid} /* {name} */; }};")
    
    pbx.append(f"\t\t{core_build_file_in_app} /* iRightMouseCore.framework in Frameworks */ = {{isa = PBXBuildFile; fileRef = {core_product_ref} /* iRightMouseCore.framework */; }};")
    pbx.append(f"\t\t{core_build_file_in_ext} /* iRightMouseCore.framework in Frameworks */ = {{isa = PBXBuildFile; fileRef = {core_product_ref} /* iRightMouseCore.framework */; }};")
    pbx.append(f"\t\t{core_build_file_in_test} /* iRightMouseCore.framework in Frameworks */ = {{isa = PBXBuildFile; fileRef = {core_product_ref} /* iRightMouseCore.framework */; }};")
    pbx.append(f"\t\t{ext_build_file_in_app} /* iRightMouseExtension.appex in PlugIns */ = {{isa = PBXBuildFile; fileRef = {ext_product_ref} /* iRightMouseExtension.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};")
    pbx.append("/* End PBXBuildFile section */\n")
    
    # PBXContainerItemProxy
    pbx.append("/* Begin PBXContainerItemProxy section */")
    pbx.append(f"\t\t{core_container_proxy_app} /* PBXContainerItemProxy */ = {{")
    pbx.append("\t\t\tisa = PBXContainerItemProxy;")
    pbx.append(f"\t\t\tcontainerPortal = {project_id} /* Project object */;")
    pbx.append("\t\t\tproxyType = 1;")
    pbx.append(f"\t\t\tremoteGlobalIDString = {core_target_id};")
    pbx.append("\t\t\tremoteInfo = iRightMouseCore;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{core_container_proxy_ext} /* PBXContainerItemProxy */ = {{")
    pbx.append("\t\t\tisa = PBXContainerItemProxy;")
    pbx.append(f"\t\t\tcontainerPortal = {project_id} /* Project object */;")
    pbx.append("\t\t\tproxyType = 1;")
    pbx.append(f"\t\t\tremoteGlobalIDString = {core_target_id};")
    pbx.append("\t\t\tremoteInfo = iRightMouseCore;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{core_container_proxy_test} /* PBXContainerItemProxy */ = {{")
    pbx.append("\t\t\tisa = PBXContainerItemProxy;")
    pbx.append(f"\t\t\tcontainerPortal = {project_id} /* Project object */;")
    pbx.append("\t\t\tproxyType = 1;")
    pbx.append(f"\t\t\tremoteGlobalIDString = {core_target_id};")
    pbx.append("\t\t\tremoteInfo = iRightMouseCore;")
    pbx.append("\t\t};")
    pbx.append("/* End PBXContainerItemProxy section */\n")
    
    # PBXFileReference
    pbx.append("/* Begin PBXFileReference section */")
    pbx.append(f"\t\t{core_product_ref} /* iRightMouseCore.framework */ = {{isa = PBXFileReference; explicitFileType = wrapper.framework; includeInIndex = 0; path = iRightMouseCore.framework; sourceTree = BUILT_PRODUCTS_DIR; }};")
    pbx.append(f"\t\t{app_product_ref} /* iRightMouse.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = iRightMouse.app; sourceTree = BUILT_PRODUCTS_DIR; }};")
    pbx.append(f"\t\t{ext_product_ref} /* iRightMouseExtension.appex */ = {{isa = PBXFileReference; explicitFileType = \"wrapper.app-extension\"; includeInIndex = 0; path = iRightMouseExtension.appex; sourceTree = BUILT_PRODUCTS_DIR; }};")
    pbx.append(f"\t\t{test_product_ref} /* iRightMouseCoreTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = iRightMouseCoreTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};")
    
    for f, fid in file_refs.items():
        name = os.path.basename(f)
        ftype = "sourcecode.swift" if f.endswith(".swift") else ("text.plist.xml" if f.endswith(".plist") or f.endswith(".entitlements") else "text")
        pbx.append(f"\t\t{fid} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {ftype}; path = \"{f}\"; sourceTree = \"<group>\"; }};")
    pbx.append("/* End PBXFileReference section */\n")
    
    # PBXFrameworksBuildPhase
    pbx.append("/* Begin PBXFrameworksBuildPhase section */")
    pbx.append(f"\t\t{app_frameworks_phase} /* Frameworks */ = {{")
    pbx.append("\t\t\tisa = PBXFrameworksBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    pbx.append(f"\t\t\t\t{core_build_file_in_app} /* iRightMouseCore.framework in Frameworks */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{ext_frameworks_phase} /* Frameworks */ = {{")
    pbx.append("\t\t\tisa = PBXFrameworksBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    pbx.append(f"\t\t\t\t{core_build_file_in_ext} /* iRightMouseCore.framework in Frameworks */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{test_frameworks_phase} /* Frameworks */ = {{")
    pbx.append("\t\t\tisa = PBXFrameworksBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    pbx.append(f"\t\t\t\t{core_build_file_in_test} /* iRightMouseCore.framework in Frameworks */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    pbx.append("/* End PBXFrameworksBuildPhase section */\n")

    # Embed the Finder Sync extension inside the application bundle.
    pbx.append("/* Begin PBXCopyFilesBuildPhase section */")
    pbx.append(f"\t\t{app_embed_extensions_phase} /* Embed App Extensions */ = {{")
    pbx.append("\t\t\tisa = PBXCopyFilesBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tdstPath = \"\";")
    pbx.append("\t\t\tdstSubfolderSpec = 13;")
    pbx.append("\t\t\tfiles = (")
    pbx.append(f"\t\t\t\t{ext_build_file_in_app} /* iRightMouseExtension.appex in PlugIns */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = \"Embed App Extensions\";")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    pbx.append("/* End PBXCopyFilesBuildPhase section */\n")
    
    # PBXGroup
    pbx.append("/* Begin PBXGroup section */")
    
    # Main group
    pbx.append(f"\t\t{main_group_id} = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    pbx.append(f"\t\t\t\t{app_group_id} /* iRightMouseApp */,")
    pbx.append(f"\t\t\t\t{core_group_id} /* Sources/iRightMouseCore */,")
    pbx.append(f"\t\t\t\t{ext_group_id} /* iRightMouseExtension */,")
    pbx.append(f"\t\t\t\t{test_group_id} /* Tests */,")
    pbx.append(f"\t\t\t\t{file_refs['Package.swift']} /* Package.swift */,")
    pbx.append(f"\t\t\t\t{file_refs['README.md']} /* README.md */,")
    pbx.append(f"\t\t\t\t{products_group_id} /* Products */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    # Products group
    pbx.append(f"\t\t{products_group_id} /* Products */ = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    pbx.append(f"\t\t\t\t{core_product_ref} /* iRightMouseCore.framework */,")
    pbx.append(f"\t\t\t\t{app_product_ref} /* iRightMouse.app */,")
    pbx.append(f"\t\t\t\t{ext_product_ref} /* iRightMouseExtension.appex */,")
    pbx.append(f"\t\t\t\t{test_product_ref} /* iRightMouseCoreTests.xctest */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = Products;")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    # App Group
    pbx.append(f"\t\t{app_group_id} /* iRightMouseApp */ = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    for f in app_files:
        pbx.append(f"\t\t\t\t{file_refs[f]} /* {os.path.basename(f)} */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseApp;")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    # Core Group
    pbx.append(f"\t\t{core_group_id} /* iRightMouseCore */ = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    for f in core_files:
        pbx.append(f"\t\t\t\t{file_refs[f]} /* {os.path.basename(f)} */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseCore;")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    # Ext Group
    pbx.append(f"\t\t{ext_group_id} /* iRightMouseExtension */ = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    for f in ext_files:
        pbx.append(f"\t\t\t\t{file_refs[f]} /* {os.path.basename(f)} */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseExtension;")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    # Test Group
    pbx.append(f"\t\t{test_group_id} /* Tests */ = {{")
    pbx.append("\t\t\tisa = PBXGroup;")
    pbx.append("\t\t\tchildren = (")
    for f in test_files:
        pbx.append(f"\t\t\t\t{file_refs[f]} /* {os.path.basename(f)} */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = Tests;")
    pbx.append("\t\t\tsourceTree = \"<group>\";")
    pbx.append("\t\t};")
    
    pbx.append("/* End PBXGroup section */\n")
    
    # PBXSourcesBuildPhase
    pbx.append("/* Begin PBXSourcesBuildPhase section */")
    
    # Core sources
    pbx.append(f"\t\t{core_sources_phase} /* Sources */ = {{")
    pbx.append("\t\t\tisa = PBXSourcesBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    for f in core_files:
        if f.endswith(".swift"):
            pbx.append(f"\t\t\t\t{build_files[f]} /* {os.path.basename(f)} in Sources */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    # App sources
    pbx.append(f"\t\t{app_sources_phase} /* Sources */ = {{")
    pbx.append("\t\t\tisa = PBXSourcesBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    for f in app_files:
        if f.endswith(".swift"):
            pbx.append(f"\t\t\t\t{build_files[f]} /* {os.path.basename(f)} in Sources */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    # Ext sources
    pbx.append(f"\t\t{ext_sources_phase} /* Sources */ = {{")
    pbx.append("\t\t\tisa = PBXSourcesBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    for f in ext_files:
        if f.endswith(".swift"):
            pbx.append(f"\t\t\t\t{build_files[f]} /* {os.path.basename(f)} in Sources */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    # Test sources
    pbx.append(f"\t\t{test_sources_phase} /* Sources */ = {{")
    pbx.append("\t\t\tisa = PBXSourcesBuildPhase;")
    pbx.append("\t\t\tbuildActionMask = 2147483647;")
    pbx.append("\t\t\tfiles = (")
    for f in test_files:
        if f.endswith(".swift"):
            pbx.append(f"\t\t\t\t{build_files[f]} /* {os.path.basename(f)} in Sources */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    pbx.append("\t\t};")
    
    pbx.append("/* End PBXSourcesBuildPhase section */\n")
    
    # PBXTargetDependency
    pbx.append("/* Begin PBXTargetDependency section */")
    pbx.append(f"\t\t{core_target_dep_app} /* PBXTargetDependency */ = {{")
    pbx.append("\t\t\tisa = PBXTargetDependency;")
    pbx.append(f"\t\t\ttarget = {core_target_id} /* iRightMouseCore */;")
    pbx.append(f"\t\t\ttargetProxy = {core_container_proxy_app} /* PBXContainerItemProxy */;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{core_target_dep_ext} /* PBXTargetDependency */ = {{")
    pbx.append("\t\t\tisa = PBXTargetDependency;")
    pbx.append(f"\t\t\ttarget = {core_target_id} /* iRightMouseCore */;")
    pbx.append(f"\t\t\ttargetProxy = {core_container_proxy_ext} /* PBXContainerItemProxy */;")
    pbx.append("\t\t};")
    
    pbx.append(f"\t\t{core_target_dep_test} /* PBXTargetDependency */ = {{")
    pbx.append("\t\t\tisa = PBXTargetDependency;")
    pbx.append(f"\t\t\ttarget = {core_target_id} /* iRightMouseCore */;")
    pbx.append(f"\t\t\ttargetProxy = {core_container_proxy_test} /* PBXContainerItemProxy */;")
    pbx.append("\t\t};")

    pbx.append(f"\t\t{ext_container_proxy_app} /* PBXContainerItemProxy */ = {{")
    pbx.append("\t\t\tisa = PBXContainerItemProxy;")
    pbx.append(f"\t\t\tcontainerPortal = {project_id} /* Project object */;")
    pbx.append("\t\t\tproxyType = 1;")
    pbx.append(f"\t\t\tremoteGlobalIDString = {ext_target_id};")
    pbx.append("\t\t\tremoteInfo = iRightMouseExtension;")
    pbx.append("\t\t};")
    pbx.append(f"\t\t{ext_target_dep_app} /* PBXTargetDependency */ = {{")
    pbx.append("\t\t\tisa = PBXTargetDependency;")
    pbx.append(f"\t\t\ttarget = {ext_target_id} /* iRightMouseExtension */;")
    pbx.append(f"\t\t\ttargetProxy = {ext_container_proxy_app} /* PBXContainerItemProxy */;")
    pbx.append("\t\t};")
    pbx.append("/* End PBXTargetDependency section */\n")
    
    # PBXNativeTarget
    pbx.append("/* Begin PBXNativeTarget section */")
    
    # Core Target (Framework)
    pbx.append(f"\t\t{core_target_id} /* iRightMouseCore */ = {{")
    pbx.append("\t\t\tisa = PBXNativeTarget;")
    pbx.append(f"\t\t\tbuildConfigurationList = {core_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseCore\" */;")
    pbx.append("\t\t\tbuildPhases = (")
    pbx.append(f"\t\t\t\t{core_sources_phase} /* Sources */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tbuildRules = (")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdependencies = (")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseCore;")
    pbx.append("\t\t\tproductName = iRightMouseCore;")
    pbx.append(f"\t\t\tproductReference = {core_product_ref} /* iRightMouseCore.framework */;")
    pbx.append("\t\t\tproductType = \"com.apple.product-type.framework\";")
    pbx.append("\t\t};")
    
    # App Target
    pbx.append(f"\t\t{app_target_id} /* iRightMouseApp */ = {{")
    pbx.append("\t\t\tisa = PBXNativeTarget;")
    pbx.append(f"\t\t\tbuildConfigurationList = {app_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseApp\" */;")
    pbx.append("\t\t\tbuildPhases = (")
    pbx.append(f"\t\t\t\t{app_sources_phase} /* Sources */,")
    pbx.append(f"\t\t\t\t{app_frameworks_phase} /* Frameworks */,")
    pbx.append(f"\t\t\t\t{app_embed_extensions_phase} /* Embed App Extensions */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tbuildRules = (")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdependencies = (")
    pbx.append(f"\t\t\t\t{core_target_dep_app} /* PBXTargetDependency */,")
    pbx.append(f"\t\t\t\t{ext_target_dep_app} /* PBXTargetDependency */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseApp;")
    pbx.append("\t\t\tproductName = iRightMouseApp;")
    pbx.append(f"\t\t\tproductReference = {app_product_ref} /* iRightMouse.app */;")
    pbx.append("\t\t\tproductType = \"com.apple.product-type.application\";")
    pbx.append("\t\t};")
    
    # Ext Target
    pbx.append(f"\t\t{ext_target_id} /* iRightMouseExtension */ = {{")
    pbx.append("\t\t\tisa = PBXNativeTarget;")
    pbx.append(f"\t\t\tbuildConfigurationList = {ext_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseExtension\" */;")
    pbx.append("\t\t\tbuildPhases = (")
    pbx.append(f"\t\t\t\t{ext_sources_phase} /* Sources */,")
    pbx.append(f"\t\t\t\t{ext_frameworks_phase} /* Frameworks */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tbuildRules = (")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdependencies = (")
    pbx.append(f"\t\t\t\t{core_target_dep_ext} /* PBXTargetDependency */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tname = iRightMouseExtension;")
    pbx.append("\t\t\tproductName = iRightMouseExtension;")
    pbx.append(f"\t\t\tproductReference = {ext_product_ref} /* iRightMouseExtension.appex */;")
    pbx.append("\t\t\tproductType = \"com.apple.product-type.app-extension\";")
    pbx.append("\t\t};")
    
    pbx.append("/* End PBXNativeTarget section */\n")
    
    # PBXProject
    pbx.append("/* Begin PBXProject section */")
    pbx.append(f"\t\t{project_id} /* Project object */ = {{")
    pbx.append("\t\t\tisa = PBXProject;")
    pbx.append("\t\t\tattributes = {")
    pbx.append("\t\t\t\tBuildIndependentTargetsInParallel = 1;")
    pbx.append("\t\t\t\tLastSwiftUpdateCheck = 1500;")
    pbx.append("\t\t\t\tLastUpgradeCheck = 1500;")
    pbx.append("\t\t\t};")
    pbx.append(f"\t\t\tbuildConfigurationList = {proj_conf_list} /* Build configuration list for PBXProject \"iRightMouse\" */;")
    pbx.append("\t\t\tcompatibilityVersion = \"Xcode 14.0\";")
    pbx.append("\t\t\tdevelopmentRegion = zh_CN;")
    pbx.append("\t\t\thasScannedForEncodings = 0;")
    pbx.append("\t\t\tknownRegions = (")
    pbx.append("\t\t\t\ten,")
    pbx.append("\t\t\t\tBase,")
    pbx.append("\t\t\t\tzh_CN,")
    pbx.append("\t\t\t);")
    pbx.append(f"\t\t\tmainGroup = {main_group_id};")
    pbx.append(f"\t\t\tproductRefGroup = {products_group_id} /* Products */;")
    pbx.append("\t\t\tprojectDirPath = \"\";")
    pbx.append("\t\t\tprojectRoot = \"\";")
    pbx.append("\t\t\ttargets = (")
    pbx.append(f"\t\t\t\t{core_target_id} /* iRightMouseCore */,")
    pbx.append(f"\t\t\t\t{app_target_id} /* iRightMouseApp */,")
    pbx.append(f"\t\t\t\t{ext_target_id} /* iRightMouseExtension */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t};")
    pbx.append("/* End PBXProject section */\n")
    
    # XCBuildConfiguration
    pbx.append("/* Begin XCBuildConfiguration section */")
    
    # Project Debug
    pbx.append(f"\t\t{proj_conf_debug} /* Debug */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;")
    pbx.append("\t\t\t\tCLANG_ENABLE_MODULES = YES;")
    pbx.append("\t\t\t\tCOPY_PHASE_STRIP = NO;")
    pbx.append("\t\t\t\tENABLE_TESTABILITY = YES;")
    pbx.append("\t\t\t\tMACOSX_DEPLOYMENT_TARGET = 13.0;")
    pbx.append("\t\t\t\tSDKROOT = macosx;")
    pbx.append("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Debug;")
    pbx.append("\t\t};")
    
    # Project Release
    pbx.append(f"\t\t{proj_conf_release} /* Release */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;")
    pbx.append("\t\t\t\tCLANG_ENABLE_MODULES = YES;")
    pbx.append("\t\t\t\tCOPY_PHASE_STRIP = NO;")
    pbx.append("\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";")
    pbx.append("\t\t\t\tENABLE_NS_ASSERTIONS = NO;")
    pbx.append("\t\t\t\tMACOSX_DEPLOYMENT_TARGET = 13.0;")
    pbx.append("\t\t\t\tSDKROOT = macosx;")
    pbx.append("\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;")
    pbx.append("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-O\";")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Release;")
    pbx.append("\t\t};")
    
    # Core Debug
    pbx.append(f"\t\t{core_conf_debug} /* Debug */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tDEFINES_MODULE = YES;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouseCore;")
    pbx.append("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME:c99extidentifier)\";")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Debug;")
    pbx.append("\t\t};")
    
    # Core Release
    pbx.append(f"\t\t{core_conf_release} /* Release */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tDEFINES_MODULE = YES;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouseCore;")
    pbx.append("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME:c99extidentifier)\";")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Release;")
    pbx.append("\t\t};")
    
    # App Debug
    pbx.append(f"\t\t{app_conf_debug} /* Debug */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tCODE_SIGN_ENTITLEMENTS = iRightMouseApp/iRightMouseApp.entitlements;")
    pbx.append("\t\t\t\tCOMBINE_HIDPI_IMAGES = YES;")
    pbx.append("\t\t\t\tINFOPLIST_FILE = iRightMouseApp/Info.plist;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouse;")
    pbx.append("\t\t\t\tPRODUCT_NAME = iRightMouse;")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Debug;")
    pbx.append("\t\t};")
    
    # App Release
    pbx.append(f"\t\t{app_conf_release} /* Release */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tCODE_SIGN_ENTITLEMENTS = iRightMouseApp/iRightMouseApp.entitlements;")
    pbx.append("\t\t\t\tCOMBINE_HIDPI_IMAGES = YES;")
    pbx.append("\t\t\t\tINFOPLIST_FILE = iRightMouseApp/Info.plist;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouse;")
    pbx.append("\t\t\t\tPRODUCT_NAME = iRightMouse;")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Release;")
    pbx.append("\t\t};")
    
    # Ext Debug
    pbx.append(f"\t\t{ext_conf_debug} /* Debug */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tCODE_SIGN_ENTITLEMENTS = iRightMouseExtension/iRightMouseExtension.entitlements;")
    pbx.append("\t\t\t\tINFOPLIST_FILE = iRightMouseExtension/Info.plist;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouse.FinderSync;")
    pbx.append("\t\t\t\tPRODUCT_NAME = iRightMouseExtension;")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Debug;")
    pbx.append("\t\t};")
    
    # Ext Release
    pbx.append(f"\t\t{ext_conf_release} /* Release */ = {{")
    pbx.append("\t\t\tisa = XCBuildConfiguration;")
    pbx.append("\t\t\tbuildSettings = {")
    pbx.append("\t\t\t\tCODE_SIGN_STYLE = Automatic;")
    pbx.append("\t\t\t\tCODE_SIGN_ENTITLEMENTS = iRightMouseExtension/iRightMouseExtension.entitlements;")
    pbx.append("\t\t\t\tINFOPLIST_FILE = iRightMouseExtension/Info.plist;")
    pbx.append("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.york.iRightMouse.FinderSync;")
    pbx.append("\t\t\t\tPRODUCT_NAME = iRightMouseExtension;")
    pbx.append("\t\t\t\tSWIFT_VERSION = 5.0;")
    pbx.append("\t\t\t};")
    pbx.append("\t\t\tname = Release;")
    pbx.append("\t\t};")
    
    pbx.append("/* End XCBuildConfiguration section */\n")
    
    # XCConfigurationList
    pbx.append("/* Begin XCConfigurationList section */")
    
    # Project List
    pbx.append(f"\t\t{proj_conf_list} /* Build configuration list for PBXProject \"iRightMouse\" */ = {{")
    pbx.append("\t\t\tisa = XCConfigurationList;")
    pbx.append("\t\t\tbuildConfigurations = (")
    pbx.append(f"\t\t\t\t{proj_conf_debug} /* Debug */,")
    pbx.append(f"\t\t\t\t{proj_conf_release} /* Release */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdefaultConfigurationIsVisible = 0;")
    pbx.append("\t\t\tdefaultConfigurationName = Release;")
    pbx.append("\t\t};")
    
    # Core List
    pbx.append(f"\t\t{core_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseCore\" */ = {{")
    pbx.append("\t\t\tisa = XCConfigurationList;")
    pbx.append("\t\t\tbuildConfigurations = (")
    pbx.append(f"\t\t\t\t{core_conf_debug} /* Debug */,")
    pbx.append(f"\t\t\t\t{core_conf_release} /* Release */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdefaultConfigurationIsVisible = 0;")
    pbx.append("\t\t\tdefaultConfigurationName = Release;")
    pbx.append("\t\t};")
    
    # App List
    pbx.append(f"\t\t{app_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseApp\" */ = {{")
    pbx.append("\t\t\tisa = XCConfigurationList;")
    pbx.append("\t\t\tbuildConfigurations = (")
    pbx.append(f"\t\t\t\t{app_conf_debug} /* Debug */,")
    pbx.append(f"\t\t\t\t{app_conf_release} /* Release */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdefaultConfigurationIsVisible = 0;")
    pbx.append("\t\t\tdefaultConfigurationName = Release;")
    pbx.append("\t\t};")
    
    # Ext List
    pbx.append(f"\t\t{ext_conf_list} /* Build configuration list for PBXNativeTarget \"iRightMouseExtension\" */ = {{")
    pbx.append("\t\t\tisa = XCConfigurationList;")
    pbx.append("\t\t\tbuildConfigurations = (")
    pbx.append(f"\t\t\t\t{ext_conf_debug} /* Debug */,")
    pbx.append(f"\t\t\t\t{ext_conf_release} /* Release */,")
    pbx.append("\t\t\t);")
    pbx.append("\t\t\tdefaultConfigurationIsVisible = 0;")
    pbx.append("\t\t\tdefaultConfigurationName = Release;")
    pbx.append("\t\t};")
    
    pbx.append("/* End XCConfigurationList section */\n")
    
    pbx.append("\t};")
    pbx.append(f"\trootObject = {project_id} /* Project object */;")
    pbx.append("}")
    
    # Write pbxproj
    pbxproj_path = os.path.join(xcode_proj_dir, "project.pbxproj")
    with open(pbxproj_path, "w", encoding="utf-8") as f:
        f.write("\n".join(pbx))
    
    # Write Scheme
    scheme_content = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.3">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{app_target_id}"
               BuildableName = "iRightMouse.app"
               BlueprintName = "iRightMouseApp"
               ReferencedContainer = "container:iRightMouse.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target_id}"
            BuildableName = "iRightMouse.app"
            BlueprintName = "iRightMouseApp"
            ReferencedContainer = "container:iRightMouse.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
</Scheme>
"""
    with open(os.path.join(shared_data_dir, "iRightMouseApp.xcscheme"), "w", encoding="utf-8") as f:
        f.write(scheme_content)
        
    print(f"✅ Generated {xcode_proj_dir}")

if __name__ == "__main__":
    main()
