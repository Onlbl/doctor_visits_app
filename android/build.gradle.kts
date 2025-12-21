allprojects {
    repositories {
        google()
        mavenCentral()
    }
    
    // Workaround for cloud_firestore Gradle issue with Gradle 8.11+
    configurations.all {
        resolutionStrategy {
            force("com.google.guava:guava:32.1.3-android")
            force("com.google.code.findbugs:jsr305:3.0.2")
            force("com.google.errorprone:error_prone_annotations:2.23.0")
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

