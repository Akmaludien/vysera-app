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

// gradle.afterProject fires after EACH project finishes evaluation — safe regardless of order.
// This avoids "Cannot run afterEvaluate when project is already evaluated" errors
// that occur when evaluationDependsOn(":app") pre-evaluates some subprojects.
gradle.afterProject {
    val android = extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)
    if (android != null) {
        // Fix namespace for plugins that use AndroidManifest.xml package instead (AGP 8+)
        if (android.namespace == null) {
            android.namespace = "dev.isar.${project.name.replace("-", "_")}"
        }
        // Fix isar_flutter_libs compileSdk=30 which is too low for its AndroidX transitive deps
        if (android.compileSdk != null && android.compileSdk!! < 35) {
            android.compileSdk = 35
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

