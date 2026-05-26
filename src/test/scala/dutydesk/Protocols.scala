package dutydesk

import io.gatling.core.Predef._
import io.gatling.http.Predef._

object Protocols {
  val baseUrl: String = sys.env.getOrElse("TARGET_URL", "http://localhost:80")

  val httpProtocol = http
    .baseUrl(baseUrl)
    .acceptHeader("application/json")
    .contentTypeHeader("application/json")
    .shareConnections  // all virtual users share one connection pool — reduces ephemeral port usage drastically
}
