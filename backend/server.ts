import "dotenv/config";
import express from "express";
import cors from "cors";
import analyzeRouter from "./routes/analyze.js";

const app = express();
const PORT = process.env.PORT ?? 3001;

app.use(cors({ 
  origin: [
    "http://localhost:5173", 
    "http://localhost:8080", 
    "http://localhost:8081",
    "http://34.213.225.37:8081"
  ] 
}));
app.use(express.json());

app.get("/health", (_req, res) => {
  res.json({ status: "ok" });
});

app.use("/", analyzeRouter);

app.listen(PORT, () => {
  console.log(`MedSight backend running at http://localhost:${PORT}`);
});
