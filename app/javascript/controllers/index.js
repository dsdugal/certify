import { application } from "controllers/application"
import ChartController from "controllers/chart_controller"
import HelloController from "controllers/hello_controller"

application.register("chart", ChartController)
application.register("hello", HelloController)
