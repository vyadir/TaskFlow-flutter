// Define las rutas REST del recurso "tasks" y las delega al controlador.
// GET /, GET /:id, POST /, PUT /:id, DELETE /:id — montadas en /api/tasks.
const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/tasksController');

router.get('/',       ctrl.getAll);
router.get('/:id',    ctrl.getById);
router.post('/',      ctrl.create);
router.put('/:id',    ctrl.update);
router.delete('/:id', ctrl.remove);

module.exports = router;
