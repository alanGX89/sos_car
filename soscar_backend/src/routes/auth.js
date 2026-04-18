const router = require('express').Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { PrismaClient } = require('@prisma/client');
const { mechDocUpload } = require('../middleware/upload');

const prisma = new PrismaClient();

function signToken(payload) {
  return jwt.sign(payload, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
}

function fileUrl(filename) {
  if (!filename) return null;
  return `${process.env.PUBLIC_URL}/uploads/mechanics/${filename}`;
}

// ── POST /api/auth/client/register ────────────────────────────────────────────
router.post('/client/register', async (req, res) => {
  try {
    const { full_name, email, phone, city, address, password } = req.body;
    if (!full_name || !email || !password)
      return res.status(400).json({ error: 'Nombre, email y contraseña son requeridos' });

    const exists = await prisma.client.findUnique({ where: { email } });
    if (exists) return res.status(409).json({ error: 'El email ya está registrado' });

    const passwordHash = await bcrypt.hash(password, 10);
    const client = await prisma.client.create({
      data: { fullName: full_name, email, phone, city, address, passwordHash },
    });

    const token = signToken({ id: client.id, role: 'client' });
    res.status(201).json({ token, user: { id: client.id, full_name: client.fullName, email } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── POST /api/auth/client/login ───────────────────────────────────────────────
router.post('/client/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const client = await prisma.client.findUnique({ where: { email } });
    if (!client || !(await bcrypt.compare(password, client.passwordHash)))
      return res.status(401).json({ error: 'Credenciales incorrectas' });
    if (!client.isActive)
      return res.status(403).json({ error: 'Cuenta desactivada' });

    const token = signToken({ id: client.id, role: 'client' });
    res.json({ token, user: { id: client.id, full_name: client.fullName, email: client.email, city: client.city } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── POST /api/auth/mechanic/register (multipart con fotos) ────────────────────
router.post('/mechanic/register', (req, res, next) => {
  mechDocUpload(req, res, async (err) => {
    if (err) return res.status(400).json({ error: err.message });
    try {
      const {
        full_name, email, phone, city, address, password, ci_number,
        birth_date, gender, zone, work_radius_km, experience_years, bio,
        hourly_rate, availability_days, availability_hours,
        has_criminal_record, license_number,
        specialties, // JSON string: ["llantas","motor","frenos"]
        services,    // JSON string: [{id, name, price, ...}]
      } = req.body;

      if (!full_name || !email || !password || !ci_number)
        return res.status(400).json({ error: 'Nombre, email, CI y contraseña son requeridos' });

      const exists = await prisma.mechanic.findFirst({
        where: { OR: [{ email }, { ciNumber: ci_number }] },
      });
      if (exists) return res.status(409).json({ error: 'Email o CI ya registrado' });

      const passwordHash = await bcrypt.hash(password, 10);

      const files = req.files || {};
      const facePhoto    = files.face_photo?.[0]?.filename;
      const idFront      = files.id_front?.[0]?.filename;
      const idBack       = files.id_back?.[0]?.filename;
      const profileImage = files.profile_image?.[0]?.filename;

      const mechanic = await prisma.mechanic.create({
        data: {
          fullName: full_name,
          email, phone, city, address,
          ciNumber: ci_number,
          birthDate: birth_date,
          gender, zone,
          workRadiusKm: work_radius_km ? parseInt(work_radius_km) : 15,
          experienceYears: experience_years,
          bio,
          hourlyRate: hourly_rate ? parseFloat(hourly_rate) : null,
          availabilityDays: availability_days,
          availabilityHours: availability_hours,
          hasCriminalRecord: has_criminal_record === 'true',
          licenseNumber: license_number,
          facePhotoPath:    facePhoto    ? fileUrl(facePhoto)    : null,
          idFrontPhotoPath: idFront      ? fileUrl(idFront)      : null,
          idBackPhotoPath:  idBack       ? fileUrl(idBack)       : null,
          profileImageUrl:  profileImage ? fileUrl(profileImage) : null,
          passwordHash,
          specialties: specialties ? {
            create: JSON.parse(specialties).map((sp) => ({ specialtyId: sp })),
          } : undefined,
          services: services ? {
            create: JSON.parse(services).map((s) => ({
              serviceId: s.id,
              name: s.name,
              price: parseFloat(s.price),
              marketMinPrice: s.marketMinPrice ? parseFloat(s.marketMinPrice) : null,
              marketMaxPrice: s.marketMaxPrice ? parseFloat(s.marketMaxPrice) : null,
              estimatedMinutes: s.estimatedMinutes ? parseInt(s.estimatedMinutes) : null,
            })),
          } : undefined,
        },
      });

      const token = signToken({ id: mechanic.id, role: 'mechanic' });
      res.status(201).json({
        token,
        mechanic: {
          id: mechanic.id,
          full_name: mechanic.fullName,
          email: mechanic.email,
          verification_status: mechanic.verificationStatus,
        },
      });
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  });
});

// ── POST /api/auth/mechanic/login ─────────────────────────────────────────────
router.post('/mechanic/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const mechanic = await prisma.mechanic.findUnique({ where: { email } });
    if (!mechanic || !(await bcrypt.compare(password, mechanic.passwordHash)))
      return res.status(401).json({ error: 'Credenciales incorrectas' });

    const token = signToken({ id: mechanic.id, role: 'mechanic' });
    res.json({
      token,
      mechanic: {
        id: mechanic.id,
        full_name: mechanic.fullName,
        email: mechanic.email,
        verification_status: mechanic.verificationStatus,
        is_verified: mechanic.isVerified,
        profile_image_url: mechanic.profileImageUrl,
        rating: mechanic.rating,
        jobs_completed: mechanic.jobsCompleted,
      },
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── POST /api/auth/admin/login ────────────────────────────────────────────────
router.post('/admin/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const admin = await prisma.admin.findUnique({ where: { email } });
    if (!admin || !(await bcrypt.compare(password, admin.passwordHash)))
      return res.status(401).json({ error: 'Credenciales incorrectas' });

    const token = signToken({ id: admin.id, role: admin.role });
    res.json({ token, admin: { id: admin.id, name: admin.name, email: admin.email, role: admin.role } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
