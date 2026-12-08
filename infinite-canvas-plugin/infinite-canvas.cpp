#define WLR_USE_UNSTABLE

#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/Compositor.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/view/window/WindowEffectsController.hpp>
#include <hyprland/src/render/transformer/Transformer.hpp>
#include <hyprland/src/render/transformer/TransformerList.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/output/Monitor.hpp>
#include <hyprland/src/managers/input/InputManager.hpp>

#include <lua.hpp>
#include <algorithm>
#include <cmath>
#include <fstream>
#include <vector>

inline HANDLE PHANDLE = nullptr;

// Global 2D Camera State
static double g_targetScale = 1.0;
static double g_curScale    = 1.0;
static double g_targetPanX  = 0.0;
static double g_curPanX     = 0.0;
static double g_targetPanY  = 0.0;
static double g_curPanY     = 0.0;

static std::vector<SP<HOOK_CALLBACK_FN>> g_hooks;

static void writeHudState() {
    std::ofstream out("/tmp/infinite-canvas-gpu.json");
    if (out.is_open()) {
        out << "{\"scale\":" << g_curScale
            << ",\"panX\":" << g_curPanX
            << ",\"panY\":" << g_curPanY << "}\n";
    }
}

namespace Render {
    class CCanvasTransformer : public IWindowTransformer {
      public:
        explicit CCanvasTransformer(PHLWINDOWREF window) : m_window(window) {}
        virtual ~CCanvasTransformer() = default;

        bool active() const override {
            return std::abs(g_curScale - 1.0) > 0.002 || std::abs(g_curPanX) > 0.5 || std::abs(g_curPanY) > 0.5;
        }

        int priority() const override {
            return 50;
        }

        bool blocksDirectScanout() const override {
            return active();
        }

        bool allocatesOutputBuffer() const override {
            return false;
        }

        CBox mapBox(const CBox& box) const {
            if (!active())
                return box;

            double cx = 960.0;
            double cy = 540.0;
            if (auto w = m_window.lock()) {
                if (auto mon = w->m_monitor.lock()) {
                    cx = mon->m_pixelSize.x * 0.5;
                    cy = mon->m_pixelSize.y * 0.5;
                }
            }

            CBox out = box;
            out.x      = cx + (box.x - cx + g_curPanX) * g_curScale;
            out.y      = cy + (box.y - cy + g_curPanY) * g_curScale;
            out.width  = std::max(1.0, box.width * g_curScale);
            out.height = std::max(1.0, box.height * g_curScale);
            return out;
        }

        CBox transformedExtents(const CBox& currentBox) const override {
            return mapBox(currentBox);
        }

        CBox transformBoxForDamage(const CBox& currentBox) const override {
            if (active()) {
                if (auto w = m_window.lock()) {
                    if (auto mon = w->m_monitor.lock())
                        return CBox{0, 0, mon->m_pixelSize.x, mon->m_pixelSize.y};
                }
            }
            return currentBox;
        }

        SWindowTransformBuffer transform(CRenderContext& ctx, const SWindowTransformBuffer& in, const SWindowTransformContext& context) override {
            SWindowTransformBuffer out = in;
            out.box = mapBox(in.box);
            out.success = true;
            return out;
        }

      private:
        PHLWINDOWREF m_window;
    };
}

static void attachToWindow(PHLWINDOW w) {
    if (!w)
        return;
    auto& list = w->effects().transformers();
    if (!list->get<Render::CCanvasTransformer>()) {
        list->emplace<Render::CCanvasTransformer>(w);
    }
}

static void attachAllWindows() {
    if (!g_pCompositor)
        return;
    for (auto const& w : g_pCompositor->m_windows) {
        if (w && w->m_isMapped)
            attachToWindow(w);
    }
}

static void damageAllMonitors() {
    if (!g_pCompositor || !g_pHyprRenderer)
        return;
    for (auto const& m : g_pCompositor->m_monitors) {
        if (m)
            g_pHyprRenderer->damageMonitor(m);
    }
}

static int luaZoomIn(lua_State* L) {
    g_targetScale = std::min(2.0, g_targetScale * 1.15);
    if (std::abs(g_targetScale - 1.0) < 0.06)
        g_targetScale = 1.0;
    attachAllWindows();
    damageAllMonitors();
    return 0;
}

static int luaZoomOut(lua_State* L) {
    g_targetScale = std::max(0.20, g_targetScale / 1.15);
    if (std::abs(g_targetScale - 1.0) < 0.06)
        g_targetScale = 1.0;
    attachAllWindows();
    damageAllMonitors();
    return 0;
}

static int luaReset(lua_State* L) {
    g_targetScale = 1.0;
    g_targetPanX  = 0.0;
    g_targetPanY  = 0.0;
    damageAllMonitors();
    return 0;
}

static int luaPan(lua_State* L) {
    double dx = luaL_optnumber(L, 1, 0.0);
    double dy = luaL_optnumber(L, 2, 0.0);
    g_targetPanX += dx / std::max(0.2, g_curScale);
    g_targetPanY += dy / std::max(0.2, g_curScale);
    attachAllWindows();
    damageAllMonitors();
    return 0;
}

APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    PHANDLE = handle;

    const std::string HASH        = __hyprland_api_get_hash();
    const std::string CLIENT_HASH = __hyprland_api_get_client_hash();
    if (HASH != CLIENT_HASH) {
        HyprlandAPI::addNotification(PHANDLE, "[infinite-canvas] Version mismatch!", CHyprColor{1.0, 0.2, 0.2, 1.0}, 5000);
        throw std::runtime_error("[infinite-canvas] Version mismatch");
    }

    attachAllWindows();

    g_hooks.push_back(Event::bus()->m_events.window.open.listen([](PHLWINDOW w) {
        attachToWindow(w);
    }));

    g_hooks.push_back(Event::bus()->m_events.tick.listen([]() {
        bool moving =
            std::abs(g_targetScale - g_curScale) > 0.0008 ||
            std::abs(g_targetPanX  - g_curPanX)  > 0.25   ||
            std::abs(g_targetPanY  - g_curPanY)  > 0.25;

        if (moving) {
            g_curScale += (g_targetScale - g_curScale) * 0.24;
            g_curPanX  += (g_targetPanX  - g_curPanX)  * 0.24;
            g_curPanY  += (g_targetPanY  - g_curPanY)  * 0.24;

            if (std::abs(g_targetScale - g_curScale) <= 0.0008) g_curScale = g_targetScale;
            if (std::abs(g_targetPanX  - g_curPanX)  <= 0.25)   g_curPanX  = g_targetPanX;
            if (std::abs(g_targetPanY  - g_curPanY)  <= 0.25)   g_curPanY  = g_targetPanY;

            writeHudState();
            damageAllMonitors();
        }
    }));

    HyprlandAPI::addLuaFunction(PHANDLE, "canvas", "zoom_in",  luaZoomIn);
    HyprlandAPI::addLuaFunction(PHANDLE, "canvas", "zoom_out", luaZoomOut);
    HyprlandAPI::addLuaFunction(PHANDLE, "canvas", "reset",    luaReset);
    HyprlandAPI::addLuaFunction(PHANDLE, "canvas", "pan",      luaPan);

    HyprlandAPI::addNotification(PHANDLE, "[infinite-canvas] GPU 2D Camera Zoom loaded!", CHyprColor{0.2, 0.9, 0.5, 1.0}, 3000);

    return {"infinite-canvas", "GPU 2D camera zoom & infinite pan transformer", "xander", "1.0"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    g_targetScale = g_curScale = 1.0;
    g_targetPanX  = g_curPanX  = 0.0;
    g_targetPanY  = g_curPanY  = 0.0;
    damageAllMonitors();
    g_hooks.clear();
}
