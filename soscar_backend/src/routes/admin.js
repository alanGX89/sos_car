const router = require('express').Router();
const { PrismaClient } = require('@prisma/client');
const { adminMiddleware } = require('../middleware/auth');

const prisma = new PrismaClient();
router.use(adminMiddleware);

// ── GET /api/admin/stats ──────────────────────────────────────────────────────
router.get('/stats', async (req, res) => {
  try {
    const [totalClients, totalMechanics, pendingMechanics, approvedMechanics,
      rejectedMechanics, totalRequests, completedRequests, activeRequests,
      emergencyRequests] = await Promise.all([
      prisma.client.count(),
      prisma.mechanic.count(),
      prisma.mechanic.count({ where: { verificationStatus: 'pending' } }),
      prisma.mechanic.count({ where: { verificationStatus: 'approved' } }),
      prisma.mechanic.count({ where: { verificationStatus: 'rejected' } }),
      prisma.serviceRequest.count(),
      prisma.serviceRequest.count({ where: { status: 'completed' } }),
      prisma.serviceRequest.count({ where: { status: { in: ['accepted', 'on_the_way', 'arrived', 'in_progress'] } } }),
      prisma.serviceRequest.count({ where: { isEmergency: true } }),
    ]);

    res.json({
      clients: { total: totalClients },
      mechanics: { total: totalMechanics, pending: pendingMechanics, approved: approvedMechanics, rejected: rejectedMechanics },
      requests: { total: totalRequests, completed: completedRequests, active: activeRequests, emergency: emergencyRequests },
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/admin/mechanics ──────────────────────────────────────────────────
router.get('/mechanics', async (req, res) => {
  try {
    const { status } = req.query;
    const where = status ? { verificationStatus: status } : {};
    const mechanics = await prisma.mechanic.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      select: {
        id: true, fullName: true, email: true, phone: true, city: true,
        ciNumber: true, rating: true, jobsCompleted: true,
        isVerified: true, isAvailable: true, verificationStatus: true,
        rejectionReason: true, profileImageUrl: true,
        facePhotoPath: true, idFrontPhotoPath: true, idBackPhotoPath: true,
        licenseNumber: true, experienceYears: true,
        createdAt: true, verifiedAt: true,
        specialties: { select: { specialtyId: true } },
      },
    });
    res.json(mechanics);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/admin/mechanics/:id/verify — aprobar o rechazar mecánico ─────────
router.put('/mechanics/:id/verify', async (req, res) => {
  try {
    const { action, rejection_reason } = req.body;
    if (!['approve', 'reject'].includes(action))
      return res.status(400).json({ error: 'action debe ser "approve" o "reject"' });

    const updated = await prisma.mechanic.update({
      where: { id: req.params.id },
      data: {
        verificationStatus: action === 'approve' ? 'approved' : 'rejected',
        isVerified: action === 'approve',
        rejectionReason: action === 'reject' ? rejection_reason : null,
        verifiedAt: action === 'approve' ? new Date() : null,
        verifiedById: req.user.id,
      },
    });
    res.json({ ok: true, mechanic: { id: updated.id, verificationStatus: updated.verificationStatus } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/admin/clients ────────────────────────────────────────────────────
router.get('/clients', async (req, res) => {
  try {
    const clients = await prisma.client.findMany({
      orderBy: { createdAt: 'desc' },
      select: {
        id: true, fullName: true, email: true, phone: true,
        city: true, isActive: true, createdAt: true,
        _count: { select: { requests: true } },
      },
    });
    res.json(clients);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/admin/requests ───────────────────────────────────────────────────
router.get('/requests', async (req, res) => {
  try {
    const { status } = req.query;
    const where = status ? { status } : {};
    const requests = await prisma.serviceRequest.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      take: 100,
      include: {
        client:   { select: { id: true, fullName: true, phone: true } },
        mechanic: { select: { id: true, fullName: true, phone: true } },
      },
    });
    res.json(requests);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
