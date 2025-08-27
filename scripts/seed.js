// scripts/seed.js
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const categories = ["Electronics", "Clothing", "Footwear", "Home", "Sports", "Books"];

function randomPrice(min = 5, max = 199) {
  return Math.round((Math.random() * (max - min) + min) * 100) / 100;
}

function randomBool() {
  return Math.random() > 0.25; // ~75% in stock
}

function makeDescription(i) {
  return `Sample description for product #${i}. High quality, great value, and loved by customers.`;
}

function makeRating(i) {
  // 3.0 to 5.0
  return Math.round(((i % 20) / 20 + 3) * 10) / 10;
}

const products = [];
for (let i = 1; i <= 120; i++) {
  const imageId = (i % 100) + 1; // picsum has many ids up to 100+
  products.push({
    id: i,
    title: `Product ${i}`,
    price: randomPrice(),
    imageUrl: `https://picsum.photos/id/${imageId}/400/400`,
    description: makeDescription(i),
    inStock: randomBool(),
    category: categories[i % categories.length],
    rating: makeRating(i)
  });
}

const outDir = path.join(__dirname, "..", "src", "data");
fs.mkdirSync(outDir, { recursive: true });
fs.writeFileSync(path.join(outDir, "products.json"), JSON.stringify(products, null, 2));

console.log(`Seeded ${products.length} products -> src/data/products.json`);
