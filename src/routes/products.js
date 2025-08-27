// src/routes/products.js
import { Router } from "express";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const router = Router();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const dataPath = path.join(__dirname, "..", "data", "products.json");

// Load products once into memory (mock database)
const products = JSON.parse(fs.readFileSync(dataPath, "utf-8"));

/**
 * GET /products
 * Query:
 *  - start (number) default 0
 *  - limit (number) default 20
 *  - q (string) search by title
 *  - category (string)
 *  - priceMin (number)
 *  - priceMax (number)
 *  - sort (string) price_asc | price_desc
 */
router.get("/", (req, res) => {
  const {
    start = "0",
    limit = "20",
    q = "",
    category = "",
    priceMin,
    priceMax,
    sort = ""
  } = req.query;

  let list = [...products];

  // Search
  if (q) {
    const term = String(q).toLowerCase();
    list = list.filter(p =>
      p.title.toLowerCase().includes(term) ||
      p.description.toLowerCase().includes(term)
    );
  }

  // Category filter
  if (category) {
    list = list.filter(p => p.category.toLowerCase() === String(category).toLowerCase());
  }

  // Price filter
  const min = priceMin !== undefined ? Number(priceMin) : undefined;
  const max = priceMax !== undefined ? Number(priceMax) : undefined;
  if (!Number.isNaN(min) && min !== undefined) {
    list = list.filter(p => p.price >= min);
  }
  if (!Number.isNaN(max) && max !== undefined) {
    list = list.filter(p => p.price <= max);
  }

  // Sorting
  if (sort === "price_asc") list.sort((a, b) => a.price - b.price);
  if (sort === "price_desc") list.sort((a, b) => b.price - a.price);

  // Pagination
  const s = Number(start) || 0;
  const l = Number(limit) || 20;
  const total = list.length;
  const page = list.slice(s, s + l);

  res.json({
    data: page,
    total,
    start: s,
    limit: l,
    hasMore: s + l < total
  });
});

/**
 * GET /products/:id
 */
router.get("/:id", (req, res) => {
  const id = Number(req.params.id);
  const product = products.find(p => p.id === id);
  if (!product) return res.status(404).json({ error: "Product not found" });
  res.json(product);
});

/**
 * GET /products/:id/reviews
 * (Static sample reviews)
 */
router.get("/:id/reviews", (req, res) => {
  const id = Number(req.params.id);
  const product = products.find(p => p.id === id);
  if (!product) return res.status(404).json({ error: "Product not found" });

  // Simple deterministic sample reviews based on id
  const sample = [
    {
      user: "Ayush",
      rating: 5 - (id % 2),
      comment: "Great product, value for money!",
      date: "2024-12-01"
    },
    {
      user: "Rohit",
      rating: 3 + (id % 3),
      comment: "Decent quality. Could be better packaging.",
      date: "2025-01-12"
    },
    {
      user: "Kashav",
      rating: 4,
      comment: "Exactly as described. Recommended.",
      date: "2025-05-20"
    }
  ];

  res.json(sample);
});

export default router;
