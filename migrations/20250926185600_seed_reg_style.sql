-- Seed a MapLibre style for Reg01012025 with a black border
-- It will appear under category "public" with name "Reg01012025"

INSERT OR IGNORE INTO styles (
    id,
    category,
    name,
    description,
    style
) VALUES (
    'c3e2a3c7-d1e6-4e67-9f7e-1c8f6b6fd901',
    'cf8cdae0-78e8-490e-84bc-b75a5d1fa625',
    'Reg01012025',
    'Default style for Reg01012025 with semi-transparent fill and black borders',
    '{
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
            "fill-opacity": 0.5,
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
);
