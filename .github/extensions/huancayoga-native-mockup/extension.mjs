import http from "node:http";
import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createCanvas, joinSession, CanvasError } from "@github/copilot-sdk/extension";
import declaration from "./extension.json" with { type: "json" };

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const instances = new Map();

function sendJson(res, status, value) {
  res.writeHead(status, {
    "Content-Type": "application/json",
    "Cache-Control": "no-store",
  });
  res.end(JSON.stringify(value));
}

function setRole(instanceId, role) {
  if (!["cliente", "admin"].includes(role)) {
    throw new CanvasError("invalid_role", "El rol debe ser cliente o admin.");
  }
  const state = instances.get(instanceId);
  if (!state) {
    throw new CanvasError("not_found", "La maqueta no está abierta.");
  }
  state.role = role;
  state.page = role === "cliente" ? "inicio" : "inicio";
  return { role: state.role, page: state.page };
}

async function openServer(instanceId) {
  const existing = instances.get(instanceId);
  if (existing) {
    return existing.url;
  }

  const state = { role: "cliente", page: "inicio", server: null, url: "" };
  const server = http.createServer(async (req, res) => {
    const url = new URL(req.url, "http://127.0.0.1");

    if (req.method === "GET" && url.pathname === "/") {
      const html = await fs.readFile(path.join(__dirname, "mockup.html"));
      res.writeHead(200, {
        "Content-Type": "text/html; charset=utf-8",
        "Cache-Control": "no-store",
      });
      res.end(html);
      return;
    }

    if (req.method === "GET" && url.pathname === "/state") {
      sendJson(res, 200, { role: state.role, page: state.page });
      return;
    }

    if (req.method === "POST" && url.pathname === "/action") {
      let body = "";
      req.on("data", chunk => {
        body += chunk;
        if (body.length > 16_384) req.destroy();
      });
      req.on("end", () => {
        try {
          const input = JSON.parse(body || "{}");
          if (input.action === "set_role") {
            sendJson(res, 200, setRole(instanceId, input.role));
          } else if (input.action === "set_page") {
            if (typeof input.page !== "string" || input.page.length > 40) {
              throw new CanvasError("invalid_page", "Página no válida.");
            }
            state.page = input.page;
            sendJson(res, 200, { role: state.role, page: state.page });
          } else {
            throw new CanvasError("unknown_action", "Acción no reconocida.");
          }
        } catch (error) {
          sendJson(res, 400, {
            code: error?.code || "invalid_request",
            message: error?.message || "Solicitud no válida.",
          });
        }
      });
      return;
    }

    sendJson(res, 404, { code: "not_found", message: "Ruta no encontrada." });
  });

  await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
  const address = server.address();
  state.server = server;
  state.url = `http://127.0.0.1:${address.port}/`;
  instances.set(instanceId, state);
  return state.url;
}

async function closeServer(instanceId) {
  const state = instances.get(instanceId);
  if (!state) return;
  if (state.server) {
    await new Promise(resolve => state.server.close(resolve));
  }
  instances.delete(instanceId);
}

const actionHandlers = {
  set_role: async ({ instanceId, input }) => setRole(instanceId, input.role),
};

await joinSession({
  canvases: declaration.canvases.map(canvas =>
    createCanvas({
      ...canvas,
      actions: canvas.actions?.map(action => ({
        ...action,
        handler: actionHandlers[action.name],
      })),
      open: async ({ instanceId }) => openServer(instanceId),
      onClose: async ({ instanceId }) => closeServer(instanceId),
    }),
  ),
});
