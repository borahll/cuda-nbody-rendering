#pragma once

#include "nbody/particles.hpp"

struct GLFWwindow;

namespace nbody
{

    class Renderer
    {
    public:
        Renderer(int width = 1000, int height = 1000);
        ~Renderer();

        Renderer(const Renderer &) = delete;
        Renderer &operator=(const Renderer &) = delete;

        [[nodiscard]] bool should_close() const;
        [[nodiscard]] bool paused() const noexcept;

        void render(const Particles &particles);
        void poll_events();

    private:
        GLFWwindow *window_ = nullptr;

        Real view_scale_ = 2.0;

        bool paused_ = false;
        bool space_pressed_ = false;
    };

}