module;

#include <span>

export module BusinessLogic.MeasurementCoordinator;

import BusinessLogic.ApplicationComponent;
import Device;

export namespace BusinessLogic
{
    class MeasurementCoordinator final : public ApplicationComponent
    {
    public:
        constexpr MeasurementCoordinator(
            std::span<Device::SourceVariant> sourcesCollection,
            std::span<Device::RecorderVariant> recordersCollection) noexcept
            : sources(sourcesCollection),
              recorders(recordersCollection)
        {
        }

        MeasurementCoordinator() = delete;
        ~MeasurementCoordinator() = default;

        MeasurementCoordinator(const MeasurementCoordinator &) = delete;
        MeasurementCoordinator(MeasurementCoordinator &&) = delete;
        MeasurementCoordinator &operator=(const MeasurementCoordinator &) = delete;
        MeasurementCoordinator &operator=(MeasurementCoordinator &&) = delete;

        [[nodiscard]] auto onInit() noexcept -> bool;
        [[nodiscard]] auto onStart() noexcept -> bool;
        [[nodiscard]] auto onStop() noexcept -> bool;

        [[nodiscard]] auto onTick() noexcept -> bool;

    private:
        std::span<Device::SourceVariant> sources;
        std::span<Device::RecorderVariant> recorders;
    };
}