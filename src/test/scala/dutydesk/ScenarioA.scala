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
        .check(bodyString.saveAs("factId"))  // response is a plain UUID JSON string: "uuid-value"
    )
    .pause(100.milliseconds)
    // Guard: only attempt Finish if Record succeeded and saved factId.
    // When status.is(201) fails, Gatling does not apply any session saves from
    // that request, so factId stays absent and the next exec would crash.
    .doIf(session => session.attributes.contains("factId")) {
      exec(
        // POST /api/v1/execution-facts/finished  body: "uuid-value" (raw JSON string)
        http("Finish Execution Fact")
          .post("/api/v1/execution-facts/finished")
          .header("Authorization", "Bearer ${jwt}")
          .header("Content-Type", "application/json")
          .body(StringBody("${factId}"))
          .check(status.is(200))
      )
    }

  val scn = scenario("Write-Heavy: Record Execution Fact")
    .feed(Feeders.participantFeeder)
    .feed(Feeders.templateFeeder)
    .exec(writeSteps)
}
