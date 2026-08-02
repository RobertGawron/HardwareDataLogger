module;

#include <span>
#include <variant>

module BusinessLogic.MeasurementCoordinator;

namespace BusinessLogic
{
    template <class Variant, class Fn>
    [[nodiscard]] constexpr bool for_each_ok(std::span<Variant> items, Fn &&fn) noexcept
    {
        for (auto &item : items)
        {
            const bool ok = std::visit(
                [&](auto &ref) noexcept -> bool
                { return fn(ref.get()); },
                item);
            if (!ok)
            {
                return false;
            }
        }
        return true;
    }

    [[nodiscard]] auto MeasurementCoordinator::onInit() noexcept -> bool
    {
        bool result = for_each_ok(sources, [](auto &s) noexcept
                                  { return s.init(); }) &&
                      for_each_ok(recorders, [](auto &r) noexcept
                                  { return r.init(); });
        return result;
    }

    [[nodiscard]] auto MeasurementCoordinator::onStart() noexcept -> bool
    {
        bool result = for_each_ok(sources, [](auto &s) noexcept
                                  { return s.start(); }) &&
                      for_each_ok(recorders, [](auto &r) noexcept
                                  { return r.start(); });
        return result;
    }

    [[nodiscard]] auto MeasurementCoordinator::onStop() noexcept -> bool
    {
        bool result = for_each_ok(sources, [](auto &s) noexcept
                                  { return s.stop(); }) &&
                      for_each_ok(recorders, [](auto &r) noexcept
                                  { return r.stop(); });
        return result;
    }

    [[nodiscard]] auto MeasurementCoordinator::onTick() noexcept -> bool
    {
        bool status{true};

        for (auto &sourceRef : sources)
        {
            std::visit(
                [&](auto &sRef) noexcept
                {
                    auto &source = sRef.get();
                    if (source.isMeasurementAvailable())
                    {

                        const auto measurement = source.getMeasurement();

                        for (auto &recorderRef : recorders)
                        {
                            const bool ok = std::visit(
                                [&](auto &rRef) noexcept -> bool
                                {
                                    return rRef.get().notify(measurement);
                                },
                                recorderRef);
                            status = status && ok;
                        }
                    }
                },
                sourceRef);
        }

        return status;
    }
}