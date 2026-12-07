const express = require("express");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    app: "Cat AI Manager",
    status: "Backend is running"
  });
});

app.post("/generate", (req, res) => {
  res.json({
    success: true,
    message: "Video request received"
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
