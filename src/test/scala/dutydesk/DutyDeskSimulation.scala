package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

class DutyDeskSimulation extends Simulation {

  setUp(
    // constantConcurrentUsers keeps N virtual users active simultaneously.
    // When one finishes, a new one starts — concurrency stays fixed.
    // This is correct for a local Docker target; constantUsersPerSec injects
    // N *new* users every second regardless of server capacity, which floods
    // the connection queue and causes "Premature close" errors.
    ScenarioC.scn.inject(
      rampConcurrentUsers(1).to(50).during(30.seconds),
      constantConcurrentUsers(50).during(5.minutes),
      rampConcurrentUsers(50).to(100).during(30.seconds),
      constantConcurrentUsers(100).during(5.minutes),
      rampConcurrentUsers(100).to(200).during(30.seconds),
      constantConcurrentUsers(200).during(5.minutes)
    )
  ).protocols(Protocols.httpProtocol)
   .assertions(
     global.responseTime.percentile(95).lt(2000),
     global.successfulRequests.percent.gt(95.0)
   )
}
