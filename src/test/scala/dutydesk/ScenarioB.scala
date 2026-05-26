package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

object ScenarioB {

  val readSteps =
    exec(
      http("Get Execution Facts")
        .get("/api/v1/execution-facts")
        .header("Authorization", "Bearer ${jwt}")
        .queryParam("from", "${from}")
        .queryParam("to", "${to}")
        .queryParam("pageSize", "50")
        .check(status.is(200))
    )
    .pause(200.milliseconds)
    .exec(
      // @GetMapping(params = {"page","pageSize"}) — both params are required
      http("Get Templates")
        .get("/api/v1/templates")
        .header("Authorization", "Bearer ${jwt}")
        .queryParam("page", "0")
        .queryParam("pageSize", "50")
        .check(status.is(200))
    )

  val scn = scenario("Read-Heavy: Get Execution Facts by Date Range")
    .feed(Feeders.participantFeeder)
    .feed(Feeders.dateRangeFeeder)
    .exec(readSteps)
}
