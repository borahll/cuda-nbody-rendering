#include "nbody/cuda/device_particles.cuh"
#include <stdexcept>

namespace nbody::cuda
{
    DeviceParticles::DeviceParticles(Index n) : _x(n), _y(n), _z(n), _vx(n), _vy(n), _vz(n), _ax(n), _ay(n), _az(n), _mass(n) {}
    DeviceParticles::DeviceParticles(const Particles &particles) : DeviceParticles(particles.size())
    {
        upload(particles);
    }
    [[nodiscard]] Index DeviceParticles::size() const noexcept
    {
        return this->_mass.size();
    }
    void DeviceParticles::upload(const Particles &particles)
    {
        const Index n = this->size();
        if (particles.size() != n)
        {
            throw std::invalid_argument("Particle count mismatch!");
        }
        this->_x.upload(particles.x.data(), n);
        this->_y.upload(particles.y.data(), n);
        this->_z.upload(particles.z.data(), n);
        this->_vx.upload(particles.vx.data(), n);
        this->_vy.upload(particles.vy.data(), n);
        this->_vz.upload(particles.vz.data(), n);
        this->_ax.upload(particles.ax.data(), n);
        this->_ay.upload(particles.ay.data(), n);
        this->_az.upload(particles.az.data(), n);
        this->_mass.upload(particles.mass.data(), n);
    }
    /*
        [[nodiscard]] DeviceParticleView view() const;
    */
    void DeviceParticles::download(Particles &particles) const
    {
        const Index n = this->size();
        if (n != particles.size())
        {
            throw std::invalid_argument("Particle Count Mismatch!");
        }
        this->_x.download(particles.x.data(), n);
        this->_y.download(particles.y.data(), n);
        this->_z.download(particles.z.data(), n);
        this->_vx.download(particles.vx.data(), n);
        this->_vy.download(particles.vy.data(), n);
        this->_vz.download(particles.vz.data(), n);
        this->_ax.download(particles.ax.data(), n);
        this->_ay.download(particles.ay.data(), n);
        this->_az.download(particles.az.data(), n);
        this->_mass.download(particles.mass.data(), n);
    }
    [[nodiscard]] Particles DeviceParticles::download() const
    {
        Particles particles(this->size());

        download(particles);

        return particles;
    }
    [[nodiscard]] DeviceParticleView DeviceParticles::view() noexcept
    {
        return {
            _x.data(), _y.data(), _z.data(),
            _vx.data(), _vy.data(), _vz.data(),
            _ax.data(), _ay.data(), _az.data(),
            _mass.data(),
            size()};
    }
}