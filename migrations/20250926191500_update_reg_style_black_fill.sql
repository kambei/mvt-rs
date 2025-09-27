-- Update existing Reg01012025 style to black fill and black border
-- This migration updates the style JSON seeded previously to ensure a fully black fill

UPDATE styles
SET style = '{
  "version": 8,
  "name": "Reg01012025",
  "sprite": "/sprites/basic",
  "glyphs": "/glyphs/{fontstack}/{range}.pbf",
  "sources": {
    "reg": {
      "type": "vector",
      "tiles": [
        "/tiles/Reg01012025/{z}/{x}/{y}.pbf"
      ],
      "minzoom": 0,
      "maxzoom": 22
    }
  },
  "layers": [
    {
      "id": "reg-fill",
      "type": "fill",
      "source": "reg",
      "source-layer": "Reg01012025",
      "paint": {
        "fill-color": "#000000",
        "fill-opacity": 1.0,
        "fill-outline-color": "#000000"
      }
    },
    {
      "id": "reg-outline",
      "type": "line",
      "source": "reg",
      "source-layer": "Reg01012025",
      "paint": {
        "line-color": "#000000",
        "line-width": 1.25
      }
    }
  ]
}'
WHERE id = 'c3e2a3c7-d1e6-4e67-9f7e-1c8f6b6fd901';
