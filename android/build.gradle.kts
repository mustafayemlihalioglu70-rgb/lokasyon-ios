allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}
subprojects {
    val configureProject = Action<Project> {
        val android = extensions.findByName("android")
        if (android != null) {
            val baseExtension = android as? com.android.build.gradle.BaseExtension
            if (baseExtension != null) {
                // Force compileSdkVersion >= 31 for all subprojects (fixes isar_flutter_libs
                // android:attr/lStar not found error in release builds)
                if (baseExtension.compileSdkVersion == null || 
                    (baseExtension.compileSdkVersion?.removePrefix("android-")?.toIntOrNull() ?: 0) < 36) {
                    baseExtension.compileSdkVersion(36)
                }
                if (baseExtension.namespace == null) {
                    baseExtension.namespace = "com.lokasyon.stub." + name.replace("-", "_")
                }
            }
        }
        
        val manifestFile = file("src/main/AndroidManifest.xml")
        if (manifestFile.exists()) {
            var content = manifestFile.readText()
            if (content.contains("package=")) {
                content = content.replace(Regex("""package="[^"]*""""), "")
                manifestFile.writeText(content)
            }
        }
    }
    
    if (state.executed) {
        configureProject.execute(this)
    } else {
        afterEvaluate {
            configureProject.execute(this)
        }
    }
}
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
