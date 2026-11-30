import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking

// Wall-clock execution variant using runBlocking (takes ~23 seconds of real time)
fun main() = runBlocking<Unit> {
    val t0 = System.nanoTime()
    fun now() = Math.round((System.nanoTime() - t0) / 1e9)
    fun log(ev: String, id: Int) =
        println(String.format("t=%2d %s %d", now(), ev, id))

    val queue = Channel<Int>(Channel.UNLIMITED)

    launch {
        for (id in 1..5) {
            delay(3_000)
            log("arrive", id)
            queue.send(id)
        }
        queue.close()
    }

    launch {
        for (id in queue) {
            log("start", id)
            delay(4_000)
            log("done", id)
        }
    }
}
