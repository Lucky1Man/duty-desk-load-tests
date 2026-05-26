package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._

object ScenarioC {

  val scn = scenario("Mixed Realistic Load (70% read / 30% write)")
    .feed(Feeders.participantFeeder)
    .feed(Feeders.templateFeeder)
    .feed(Feeders.dateRangeFeeder)
    .randomSwitch(
      70.0 -> exec(ScenarioB.readSteps),
      30.0 -> exec(ScenarioA.writeSteps)
    )
}
