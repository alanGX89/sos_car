const router = require('express').Router();
const { PrismaClient } = require('@prisma/client');
const { authMiddleware } = require('../middleware/auth');

const prisma = new PrismaClient();

// ── GET /api/mechanics — lista pública de mecánicos verificados ───────────────
router.get('/', async (req, res) => {
  try {
    const { city, specialty, available } = req.query;
    const where = { isVerified: true, verificationStatus: 'approved' };
    if (city) where.city = { contains: city, mode: 'insensitive' };
    if (available === 'true') where.isAvailable = true;

    const mechanics = await prisma.mechanic.findMany({
      where,
      select: {
        id: true, fullName: true, city: true, zone: true,
        profileImageUrl: true, rating: true, jobsCompleted: true,
        bio: true, hourlyRate: true, workRadiusKm: true,
        isAvailable: true, experienceYears: true,
        latitude: true, longitude: true,
        specialties: { select: { specialtyId: true } },
        services:   { select: { id: true, name: true, price: true, estimatedMinutes: true } },
      },
      orderBy: [{ rating: 'desc' }, { jobsCompleted: 'desc' }],
    });

    // Filtrar por especialidad si se envía
    const filtered = specialty
      ? mechanics.filter((m) => m.specialties.some((s) => s.specialtyId === specialty))
      : mechanics;

    res.json(filtered);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/mechanics/:id — detalle de un mecánico ──────────────────────────
router.get('/:id', async (req, res) => {
  try {
    const mechanic = await prisma.mechanic.findUnique({
      where: { id: req.params.id },
      select: {
        id: true, fullName: true, city: true, zone: true,
        profileImageUrl: true, rating: true, jobsCompleted: true,
        bio: true, hourlyRate: true, workRadiusKm: true,
        isAvailable: true, isVerified: true, experienceYears: true,
        availabilityDays: true, availabilityHours: true,
        latitude: true, longitude: true,
        specialties: { select: { specialtyId: true } },
        services: true,
      },
    });
    if (!mechanic) return res.status(404).json({ error: 'Mecánico no encontrado' });
    res.json(mechanic);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/mechanics/me/availability — toggle disponibilidad ────────────────
router.put('/me/availability', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mechanic')
      return res.status(403).json({ error: 'Solo mecánicos' });

    const { is_available } = req.body;
    const updated = await prisma.mechanic.update({
      where: { id: req.user.id },
      data: { isAvailable: Boolean(is_available) },
      select: { id: true, isAvailable: true },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
