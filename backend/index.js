const express = require("express");
const client = require("prom-client");

const app = express();
const PORT = 3000;

app.use(express.json());

const register = new client.Registry();

client.collectDefaultMetrics({ register });

const requestCounter = new client.Counter({
  name: "http_requests_total",
  help: "Total number of HTTP requests",
  labelNames: ["method", "route", "status_code"],
  registers: [register]
});

const requestDuration = new client.Histogram({
  name: "http_request_duration_seconds",
  help: "HTTP request duration in seconds",
  labelNames: ["method", "route"],
  buckets: [0.05, 0.1, 0.25, 0.5, 1, 2, 5],
  registers: [register]
});

app.use((req, res, next) => {
  if (req.path === "/metrics") return next();

  const end = requestDuration.startTimer();

  res.on("finish", () => {
    const route = req.route?.path || req.path;

    requestCounter.inc({
      method: req.method,
      route,
      status_code: String(res.statusCode)
    });

    end({
      method: req.method,
      route
    });
  });

  next();
});

app.get("/", (req, res) => {
  res.json({ message: "TaskFlow backend is running" });
});

app.get("/health", (req, res) => {
  res.json({ status: "healthy" });
});

app.get("/api/health", (req, res) => {
  res.json({ status: "healthy" });
});

app.get("/api/test-error", (req, res) => {
  res.status(500).json({ error: "Test error for monitoring" });
});

app.get("/metrics", async (req, res) => {
  res.set("Content-Type", register.contentType);
  res.end(await register.metrics());
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Backend running on port ${PORT}`);
});
