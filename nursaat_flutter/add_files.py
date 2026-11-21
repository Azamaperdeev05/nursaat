import os
import hashlib

def generate_uuid(seed):
    h = hashlib.sha1(seed.encode('utf-8')).hexdigest()
    # Xcode UUIDs are 24-character uppercase hex strings
    return h[:24].upper()

def add_files_to_pbxproj():
    pbxproj_path = "macos/Runner.xcodeproj/project.pbxproj"
    if not os.path.exists(pbxproj_path):
        print(f"Error: {pbxproj_path} not found.")
        return

    with open(pbxproj_path, "r", encoding="utf-8") as f:
        content = f.read()

    files = [
        {"name": "Models.swift", "path": "Models.swift"},
        {"name": "LocationManager.swift", "path": "LocationManager.swift"},
        {"name": "AppState.swift", "path": "AppState.swift"},
        {"name": "CommonComponents.swift", "path": "Views/CommonComponents.swift"},
        {"name": "CitySearchView.swift", "path": "Views/CitySearchView.swift"},
        {"name": "NativeHomeView.swift", "path": "Views/NativeHomeView.swift"},
        {"name": "NativePrayerTimesView.swift", "path": "Views/NativePrayerTimesView.swift"},
        {"name": "NativeLibraryView.swift", "path": "Views/NativeLibraryView.swift"},
        {"name": "NativeTasbihView.swift", "path": "Views/NativeTasbihView.swift"},
        {"name": "NativeAssistantView.swift", "path": "Views/NativeAssistantView.swift"},
        {"name": "NativeProfileView.swift", "path": "Views/NativeProfileView.swift"},
        {"name": "NativeOnboardingView.swift", "path": "Views/NativeOnboardingView.swift"},
        {"name": "NativeMainView.swift", "path": "Views/NativeMainView.swift"}
    ]

    for f_info in files:
        name = f_info["name"]
        path = f_info["path"]
        
        # Unique IDs
        file_uuid = generate_uuid(f"file_ref_{name}")
        build_uuid = generate_uuid(f"build_file_{name}")

        # Check if already added
        if file_uuid in content:
            print(f"{name} already in pbxproj, skipping.")
            continue

        print(f"Adding {name} to project.pbxproj...")

        # 1. Add to PBXBuildFile section
        build_file_entry = f"\t\t{build_uuid} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_uuid} /* {name} */; }};\n"
        content = content.replace(
            "/* Begin PBXBuildFile section */\n",
            "/* Begin PBXBuildFile section */\n" + build_file_entry
        )

        # 2. Add to PBXFileReference section
        file_ref_entry = f"\t\t{file_uuid} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {path}; sourceTree = \"<group>\"; }};\n"
        content = content.replace(
            "/* Begin PBXFileReference section */\n",
            "/* Begin PBXFileReference section */\n" + file_ref_entry
        )

        # 3. Add to Runner group
        # Find:
        # 33FAB671232836740065AC1E /* Runner */ = {
        #             isa = PBXGroup;
        #             children = (
        # We target the children array of Runner PBXGroup.
        group_search = "33FAB671232836740065AC1E /* Runner */ = {\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n"
        content = content.replace(
            group_search,
            group_search + f"\t\t\t\t{file_uuid} /* {name} */,\n"
        )

        # 4. Add to Sources build phase
        # Find:
        # 33CC10E92044A3C60003C045 /* Sources */ = {
        #             isa = PBXSourcesBuildPhase;
        #             buildActionMask = 2147483647;
        #             files = (
        sources_search = "33CC10E92044A3C60003C045 /* Sources */ = {\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n"
        content = content.replace(
            sources_search,
            sources_search + f"\t\t\t\t{build_uuid} /* {name} in Sources */,\n"
        )

    with open(pbxproj_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(" project.pbxproj successfully updated!")

if __name__ == "__main__":
    add_files_to_pbxproj()
