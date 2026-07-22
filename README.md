# Chartwright

A mobile-native data visualization and sense-making tool. It is not a desktop BI platform with a phone client bolted on. Chartwright leverages what a phone *is*—a camera, always present, and one-handed—to solve ad-hoc analysis in the real world.

Point your camera at a printed table, paste unstructured text, or import *any* data file (CSV, JSON, Parquet, Excel, PDF), and get interactive charts, PPT-style presentation decks, explainable flowcharts, or swipeable flashcards in seconds. All driven by an architecture that structurally prevents data hallucination.

## The architecture boundary (Zero-Hallucination)

The core differentiator of Chartwright is the strict isolation of the LLM from data values. Every competitor with AI (Power BI Copilot, ThoughtSpot Spotter) sends data to the LLM. Chartwright does not.

The LLM is called up to 5 times. **It never receives a data value in any call.**

**Deterministic Zone (all values live here):**
- ML Kit OCR extraction & Parsers (CSV/Parquet/JSON/Excel)
- Spatial reassembly (bounding box grid sorting)
- DuckDB on-device engine
- Facts computation and SQL execution

**LLM Zone (never sees a cell value):**
- Table structure labeling (Call #1: headers + regex patterns)
- Chart spec generation (Call #2: metadata only)
- Slide Narrative generation (Call #3: pre-computed facts object only)
- Prompt-to-SQL (Call #4: outputs DuckDB SQL, not answers)
- Logic/Concept Extraction (Call #5: outputs Mermaid.js flowcharts / Flashcards)

## The three pipelines

### 1. Universal Data → Validated Charts & Presentations
The user points their camera at a printed table, or imports a file (CSV, Parquet, Excel). 
- **For Camera:** Google ML Kit extracts text blocks. A deterministic algorithm reassembles the 2D grid. The user confirms the grid in a "Confirm-and-Edit" Trust UI. 
- **For Files:** DuckDB/local parsers ingest the data natively.
The LLM structures the headers. The verified data is loaded into an in-memory DuckDB instance. The LLM then generates a chart specification based solely on DuckDB schema metadata, which is rendered via `fl_chart`. 
*Bonus:* DuckDB pre-computes a "Facts Object" (e.g. metrics and aggregations). The LLM reads this and phrases a slide narrative, generating a swipeable, PPT-style presentation deck with highlight metrics.

### 2. Paste → Unstructured Text → Flowchart
The user pastes complex text (from Slack, an email, or an article). The LLM extracts the logical flow, decision trees, and conceptual relationships, outputting structured Mermaid.js syntax. The app renders this interactively, allowing the user to pan and zoom through tough concepts.

### 3. PDF → Text Chunks → Flashcards
The user imports a large PDF. A local Dart library extracts the text. The text is chunked and processed by the LLM to extract key concepts, outputting a structured JSON array of Q&A pairs. The app displays these in a Tinder-style swipeable flashcard deck.

## Mobile layout & design system

- **The Newspaper Aesthetic:** The app is completely monochrome. Crisp white backgrounds with deep black text in light mode, inverted for dark mode. The only colors allowed in the entire application are the primary colors used inside the charts themselves, making the data "pop" instantly.
- **Micro-Interactions:** Tap-and-scrub tooltips on line charts. Horizontal swiping to toggle chart types. Tap a bar to cross-filter the rest of the feed.
- **Vertical Feed & Swipeable Decks:** One chart per card in a scrollable feed, or horizontal swipes for PPT-style presentations.

## Repository layout

```text
lib/
  ingest/           # Camera, ML Kit OCR, Universal parsers (CSV, Parquet, Excel, PDF)
  schema/           # Type inference (regex) and DuckDB profilers
  query/            # DuckDB engine, Prompt-to-SQL translators, Facts Builder
  ai/               # LLM clients, Prompts, Validators (Zero-Hallucination)
  charts/           # Rule-based chart selector, fl_chart renderers
  flowcharts/       # Mermaid.js renderers
  ui/               # Newspaper theme, screens, PPT Decks, Flashcards
  models/           # Data models
```

## Local development

```bash
flutter pub get
flutter test
flutter run
```

*Note: API keys are passed via `--dart-define` and never hardcoded in the client binary.*
