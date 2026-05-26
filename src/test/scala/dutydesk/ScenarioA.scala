package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

object ScenarioA {

  val writeSteps =
    exec(
      http("Record Execution Fact")
        .post("/api/v1/execution-facts")
        .header("Authorization", "Bearer ${jwt}")
        .body(StringBody("""{"executorId":"${executorId}","templateId":"${templateId}"}"""))
        .check(status.is(201))
        .check(jsonPath("$.id").saveAs("factId"))
    )
    .pause(100.milliseconds)
    .exec(
      http("Finish Execution Fact")
        .patch("/api/v1/execution-facts/${factId}/finish")
        .header("Authorization", "Bearer ${jwt}")
        .check(status.is(200))
    )

  val scn = scenario("Write-Heavy: Record Execution Fact")
    .feed(Feeders.participantFeeder)
    .feed(Feeders.templateFeeder)
    .exec(writeSteps)
}
