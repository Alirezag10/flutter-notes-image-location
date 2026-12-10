// Keep federated plugins on the same Android Gradle Plugin as the app.
// This also avoids resolving older plugin-local AGP versions independently.
allprojects {
    buildscript.configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "com.android.tools.build" && requested.name == "gradle") {
                useVersion("9.3.1")
                because("Match the Flutter 3.50 Android template")
            }
        }
    }

    repositories {
        // Optional mirror for networks where Google Maven is unreachable.
        providers.gradleProperty("googleMavenMirror").orNull?.let { mirror ->
            maven {
                url = uri(mirror)
                content {
                    includeGroupByRegex("androidx\\..*")
                    includeGroupByRegex("com\\.android.*")
                    includeGroupByRegex("com\\.google.*")
                }
            }
        }
        google {
            content { excludeGroup("io.flutter") }
        }
        mavenCentral {
            content { excludeGroup("io.flutter") }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
