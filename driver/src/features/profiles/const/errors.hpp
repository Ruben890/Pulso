#pragma once

namespace pulso::profilesErrors {
inline constexpr char executablePathTooLong[] = "Executable path too long";
inline constexpr char profileExceeds64Kib[] = "Profile exceeds 64 KiB";
inline constexpr char invalidOrDuplicateProfile[] = "Invalid or duplicate profile ";
inline constexpr char emptyCatalogVariant[] = "Empty catalog variant";
inline constexpr char invalidReportIdType[] = "Invalid report ID type";
inline constexpr char invalidReportId[] = "Invalid report ID";
inline constexpr char invalidCatalogMetadata[] = "Invalid catalog metadata";
} // namespace pulso::profilesErrors
