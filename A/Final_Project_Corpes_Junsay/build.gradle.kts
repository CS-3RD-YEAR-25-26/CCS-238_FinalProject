plugins {
    kotlin("jvm") version "2.2.20"
}

group = "ccs238"
version = "1.0.0"

repositories {
    mavenCentral()
}

dependencies {
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.11.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.11.0")
    testImplementation(kotlin("test"))
}

val problems = listOf(
    Triple("p1", "01-shapes/kotlin", "ShapesKt"),
    Triple("p2", "02-generator/kotlin", "FibKt"),
    Triple("p3", "03-queue-sim/kotlin", "QueueKt"),
    Triple("p4", "04-null-refs/kotlin", "NullRefKt"),
)

problems.forEach { (id, dir, defaultMain) ->
    val ss = sourceSets.create(id)
    kotlin.sourceSets.maybeCreate(id).kotlin {
        srcDir(dir)
        exclude("*Err.kt", "*Bad.kt")
    }

    configurations.named("${id}Implementation") {
        extendsFrom(configurations.getByName("implementation"))
    }

    tasks.register<JavaExec>("run${id.replaceFirstChar { it.uppercase() }}") {
        group = "application"
        description = "Run main Kotlin program in $dir"
        classpath = ss.runtimeClasspath
        mainClass.set(providers.gradleProperty("mainClass").orElse(defaultMain))
    }
}

// Secondary runnable variants
tasks.register<JavaExec>("runP1Leak") {
    group = "application"
    description = "Run P1 initialization-order hazard (Leak.kt)"
    classpath = sourceSets["p1"].runtimeClasspath
    mainClass.set("LeakKt")
}

tasks.register<JavaExec>("runP3Real") {
    group = "application"
    description = "Run P3 real-time runBlocking simulation (QueueReal.kt)"
    classpath = sourceSets["p3"].runtimeClasspath
    mainClass.set("QueueRealKt")
}

// Intentional compile-error verification source sets (expected to fail compilation)
listOf(
    "checkP1FinalErr" to "01-shapes/kotlin/FinalErr.kt",
    "checkP1SealedErr" to "01-shapes/kotlin/SealedErr.kt",
    "checkP4NullRefBad" to "04-null-refs/kotlin/NullRefBad.kt",
).forEach { (ssName, filePath) ->
    val f = file(filePath)
    sourceSets.create(ssName)
    kotlin.sourceSets.maybeCreate(ssName).kotlin {
        srcDir(f.parentFile)
        include(f.name)
    }
}