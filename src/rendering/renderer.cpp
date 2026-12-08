#include "nbody/rendering/renderer.hpp"

#include <GLFW/glfw3.h>
#include <stdexcept>

namespace nbody
{

    Renderer::Renderer(int width, int height)
    {
        if (!glfwInit())
        {
            throw std::runtime_error(
                "Failed to initialize GLFW.");
        }

        glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 2);
        glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 1);

        window_ = glfwCreateWindow(
            width,
            height,
            "N-Body Simulator",
            nullptr,
            nullptr);

        if (!window_)
        {
            glfwTerminate();

            throw std::runtime_error(
                "Failed to create GLFW window.");
        }

        glfwMakeContextCurrent(window_);

        // Enable VSync
        glfwSwapInterval(1);

        // Background color
        glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
    }

    Renderer::~Renderer()
    {
        glfwDestroyWindow(window_);
        glfwTerminate();
    }

    bool Renderer::should_close() const
    {
        return glfwWindowShouldClose(window_);
    }

    bool Renderer::paused() const noexcept
    {
        return paused_;
    }

    void Renderer::poll_events()
    {
        glfwPollEvents();

        if (glfwGetKey(window_, GLFW_KEY_ESCAPE) == GLFW_PRESS)
        {
            glfwSetWindowShouldClose(window_, GLFW_TRUE);
        }

        const bool space =
            glfwGetKey(window_, GLFW_KEY_SPACE) == GLFW_PRESS;

        if (space && !space_pressed_)
        {
            paused_ = !paused_;
        }

        space_pressed_ = space;

        if (glfwGetKey(window_, GLFW_KEY_UP) == GLFW_PRESS)
        {
            view_scale_ *= 0.98;
        }

        if (glfwGetKey(window_, GLFW_KEY_DOWN) == GLFW_PRESS)
        {
            view_scale_ *= 1.02;
        }
    }

    void Renderer::render(const Particles &particles)
    {
        int width, height;

        glfwGetFramebufferSize(window_, &width, &height);

        if (width == 0 || height == 0)
            return;

        glViewport(0, 0, width, height);

        const double aspect =
            static_cast<double>(width) / height;

        glMatrixMode(GL_PROJECTION);
        glLoadIdentity();

        glOrtho(
            -view_scale_ * aspect,
            view_scale_ * aspect,
            -view_scale_,
            view_scale_,
            -1.0,
            1.0);

        glMatrixMode(GL_MODELVIEW);
        glLoadIdentity();

        glClear(GL_COLOR_BUFFER_BIT);

        glPointSize(particles.size() <= 10 ? 10.0f : 2.0f);

        glColor3f(1.0f, 1.0f, 1.0f);

        glBegin(GL_POINTS);

        for (Index i = 0; i < particles.size(); ++i)
        {
            glVertex2d(
                particles.x[i],
                particles.y[i]);
        }

        glEnd();

        glfwSwapBuffers(window_);
    }

}