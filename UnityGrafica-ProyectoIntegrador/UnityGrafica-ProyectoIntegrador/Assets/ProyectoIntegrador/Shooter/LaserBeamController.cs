using UnityEngine;

public class LaserBeamController : MonoBehaviour
{
    [Header("Referencias")]
    [SerializeField] private GameObject laserBeam;
    [SerializeField] private Transform firePoint;
    [SerializeField] private LayerMask impactLayers;

    [Header("Configuracion")]
    [SerializeField] private float beamDuration = 0.5f;
    [SerializeField] private float maxDistance = 20f;
    [SerializeField] private float originalBeamLength = 5f;

    [Header("Animacion del grosor")]
    [SerializeField]
    private AnimationCurve thicknessCurve =
        new AnimationCurve(
            new Keyframe(0f, 0f),
            new Keyframe(0.15f, 1f),
            new Keyframe(0.35f, 1f),
            new Keyframe(1f, 0f)
        );

    private bool impactTriggered;
    private bool isShooting;
    private float elapsedTime;
    private Vector3 originalScale;

    private void Start()
    {
        originalScale = laserBeam.transform.localScale;
        laserBeam.SetActive(false);
    }

    public void Shoot()
    {
        elapsedTime = 0f;
        isShooting = true;

        impactTriggered = false;

        laserBeam.SetActive(true);
        UpdateBeam(0f);
    }

    private void LateUpdate()
    {
        if (!isShooting)
            return;

        elapsedTime += Time.deltaTime;

        float progress = Mathf.Clamp01(
            elapsedTime / beamDuration
        );

        UpdateBeam(progress);

        if (progress >= 1f)
        {
            isShooting = false;
            laserBeam.SetActive(false);
        }
    }

    private void UpdateBeam(float progress)
    {
        Vector3 origin = firePoint.position;
        Vector3 direction = firePoint.forward;

        float distance = maxDistance;

        if (Physics.Raycast(origin, direction,
            out RaycastHit hit, maxDistance, impactLayers))
        {
            distance = hit.distance;

            if (!impactTriggered && progress >= 0.15f)
            {
                ImpactDecalController impactController = hit.collider.GetComponentInParent<ImpactDecalController>();

                if (impactController != null)
                {
                    impactController.PlayImpact(hit.point);

                    impactTriggered = true;
                }
            }
        }

        //actualizar posicion y rotacion
        laserBeam.transform.position = origin;

        laserBeam.transform.rotation =
            Quaternion.LookRotation(direction);

        //obtener el grosor segun la curva
        float thickness = Mathf.Max(
            0f, thicknessCurve.Evaluate(progress)
        );

        //animar grosor y ajustar longitud
        laserBeam.transform.localScale = new Vector3(
            originalScale.x * thickness,
            originalScale.y * thickness,
            distance / originalBeamLength
        );
    }
}
