package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

class DutyDeskSimulation extends Simulation {

  setUp(
    ScenarioC.scn.inject(
      rampUsers(50).during(60.seconds),
      constantUsersPerSec(50).during(5.minutes),
      rampUsersPerSec(50).to(100).during(60.seconds),
      constantUsersPerSec(100).during(5.minutes),
      rampUsersPerSec(100).to(200).during(60.seconds),
      constantUsersPerSec(200).during(5.minutes)
    )
  ).protocols(Protocols.httpProtocol)
   .assertions(
     global.responseTime.percentile(95).lt(2000),
     global.successfulRequests.percent.gt(99.0)
   )
}
