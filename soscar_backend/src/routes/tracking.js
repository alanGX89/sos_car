const router = require('express').Router();
const { PrismaClient } = require('@prisma/client');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

const prisma = new PrismaClient();

// ── PUT /api/tracking/location — mecánico actualiza GPS ──────────────────────
// La app Flutter envía la posición cada vez que se mueve ≥ 10 metros o cada 5s
router.put('/location', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mechanic')
      return res.status(403).json({ error: 'Solo mecánicos pueden actualizar ubicación' });

    const { latitude, longitude } = req.body;
    if (!latitude || !longitude)
      return res.status(400).json({ error: 'latitude y longitude requeridos' });

    await prisma.mechanic.update({
      where: { id: req.user.id },
      data: {
        latitude:         parseFloat(latitude),
        longitude:        parseFloat(longitude),
        locationUpdatedAt: new Date(),
      },
    });

    res.json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/tracking/mechanic/:id — cliente sigue a su mecánico ─────────────
// Polling cada 5s desde la pantalla de tracking del cliente
router.get('/mechanic/:id', authMiddleware, async (req, res) => {
  try {
    const mechanic = await prisma.mechanic.findUnique({
      where: { id: req.params.id },
      select: {
        id: true, fullName: true, phone: true,
        profileImageUrl: true, rating: true,
        latitude: true, longitude: true, locationUpdatedAt: true,
      },
    });
    if (!mechanic) return res.status(404).json({ error: 'Mecánico no encontrado' });
    res.json(mechanic);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/tracking/live — admin ve todos los mecánicos activos ─────────────
router.get('/live', adminMiddleware, async (req, res) => {
  try {
    const tenMinutesAgo = new Date(Date.now() - 10 * 60 * 1000);

    // Mecánicos disponibles con GPS reciente
    const mechanics = await prisma.mechanic.findMany({
      where: {
        isAvailable: true,
        isVerified: true,
        latitude:  { not: null },
        longitude: { not: null },
        locationUpdatedAt: { gte: tenMinutesAgo },
      },
      select: {
        id: true, fullName: true, phone: true,
        profileImageUrl: true, latitude: true, longitude: true,
        locationUpdatedAt: true, rating: true,
        specialties: { select: { specialtyId: true } },
      },
    });

    // Trabajos activos (accepted / on_the_way / arrived / in_progress)
    const activeJobs = await prisma.serviceRequest.findMany({
      where: {
        status: { in: ['accepted', 'on_the_way', 'arrived', 'in_progress'] },
        latitude:  { not: null },
        longitude: { not: null },
      },
      select: {
        id: true, status: true, serviceId: true, agreedPrice: true,
        latitude: true, longitude: true,   // ubicación del vehículo del cliente
        createdAt: true, isEmergency: true,
        vehicleType: true, vehicleBrand: true, vehicleModel: true,
        problemType: true, licensePlate: true,
        client:   { select: { id: true, fullName: true, phone: true } },
        mechanic: {
          select: {
            id: true, fullName: true, phone: true,
            latitude: true, longitude: true, profileImageUrl: true,
          },
        },
      },
    });

    res.json({ mechanics, activeJobs });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
