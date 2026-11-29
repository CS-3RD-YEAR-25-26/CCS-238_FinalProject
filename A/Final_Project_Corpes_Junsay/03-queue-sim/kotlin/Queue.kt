import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest

// Virtual-time discrete-event simulation using kotlinx.coroutines.test
fun main() = runTest {
    fun log(ev: String, id: Int) =
        println(String.format("t=%2d %s %d", currentTime / 1000, ev, id))

    val queue = Channel<Int>(Channel.UNLIMITED)

    // Child coroutine 1: Arrival generator (1 simulated unit = 1,000 ms)
    launch {
        for (id in 1..5) {
            delay(3_000)
            log("arrive", id)
            queue.send(id)
        }
        queue.close()
    }

    // Child coroutine 2: Single server consuming from channel
    launch {
        for (id in queue) {
            log("start", id)
            delay(4_000)
            log("done", id)
        }
    }
}
