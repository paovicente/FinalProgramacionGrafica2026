using System.Collections;
using UnityEngine;

public class ImpactDecalController : MonoBehaviour
{
    [Header("Referencias")]
    [SerializeField] private Renderer wallRenderer;

    [Header("Energia del impacto")]
    [SerializeField] private float initialHeat = 5f;
    [SerializeField] private float coolingDuration = 3f;
    [SerializeField] private float fadeDuration = 2f;

    [Header("Expansion del impacto")]
    [SerializeField] private float growthDuration = 1.5f;
    //[SerializeField] private float innerRadius = 0.3f;
    //[SerializeField] private float outerRadius = 0.8f;


    private MaterialPropertyBlock propertyBlock;
    private Coroutine coolingCoroutine;

    private static readonly int ImpactPositionID =
        Shader.PropertyToID("_ImpactPosition");

    private static readonly int ImpactActiveID =
        Shader.PropertyToID("_ImpactActive");

    private static readonly int ImpactHeatID =
        Shader.PropertyToID("_ImpactHeat");

    private static readonly int CrackGrowthID =
        Shader.PropertyToID("_CrackGrowth");
    
    /* private static readonly int InnerRadiusID =
     Shader.PropertyToID("_ImpactInnerRadius");

     private static readonly int OuterRadiusID =
         Shader.PropertyToID("_ImpactOuterRadius");*/

    private void Awake()
    {
        propertyBlock = new MaterialPropertyBlock();

        wallRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetFloat(ImpactActiveID, 0f);
        propertyBlock.SetFloat(ImpactHeatID, 0f);
        propertyBlock.SetFloat(CrackGrowthID, 0f);

        wallRenderer.SetPropertyBlock(propertyBlock);
    }

    public void PlayImpact(Vector3 impactPosition)
    {
        if (coolingCoroutine != null)
            StopCoroutine(coolingCoroutine);

        wallRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetVector(
            ImpactPositionID, impactPosition
        );

        //activar la quemadura inmediatamente
        propertyBlock.SetFloat(ImpactActiveID, 1f);

        //establecer la energia inicial
        propertyBlock.SetFloat(ImpactHeatID, initialHeat);

        //comenzar sin grietas
        propertyBlock.SetFloat(CrackGrowthID, 0f);

        wallRenderer.SetPropertyBlock(propertyBlock);

        coolingCoroutine = StartCoroutine(CoolDown());
    }

    private IEnumerator CoolDown()
    {
        float elapsed = 0f;

        // ETAPA 1: Crecimiento de las grietas
        while (elapsed < growthDuration)
        {
            yield return null;

            elapsed += Time.deltaTime;

            float progress = Mathf.Clamp01(
                elapsed / growthDuration
            );

            progress = Mathf.SmoothStep(0f, 1f, progress);

            SetCrackGrowth(progress);
        }

        SetCrackGrowth(1f);

        // ETAPA 2: Enfriamiento de las grietas
        elapsed = 0f;

        while (elapsed < coolingDuration)
        {
            yield return null;

            elapsed += Time.deltaTime;

            float progress = Mathf.Clamp01(
                elapsed / coolingDuration
            );

            float heat = Mathf.Lerp(
                initialHeat, 0f, progress
            );

            SetHeat(heat);
        }

        SetHeat(0f);

        // ETAPA 3: Desaparicion del impacto
        elapsed = 0f;

        while (elapsed < fadeDuration)
        {
            yield return null;

            elapsed += Time.deltaTime;

            float progress = Mathf.Clamp01(
                elapsed / fadeDuration
            );

            float active = Mathf.Lerp(
                1f, 0f, progress
            );

            SetImpactActive(active);
        }

        SetImpactActive(0f);
        SetCrackGrowth(0f);

        coolingCoroutine = null;
    }

    private void SetHeat(float heat)
    {
        wallRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetFloat(ImpactHeatID, heat);

        wallRenderer.SetPropertyBlock(propertyBlock);
    }

    private void SetImpactActive(float active)
    {
        wallRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetFloat(
            ImpactActiveID, active
        );

        wallRenderer.SetPropertyBlock(propertyBlock);
    }

    private void SetCrackGrowth(float growth)
    {
        wallRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetFloat(
            CrackGrowthID, growth
        );

        wallRenderer.SetPropertyBlock(propertyBlock);
    }
    
    /* private void SetImpactRadius(
     float inner, float outer)
     {
         wallRenderer.GetPropertyBlock(propertyBlock);

         propertyBlock.SetFloat(InnerRadiusID, inner);
         propertyBlock.SetFloat(OuterRadiusID, outer);

         wallRenderer.SetPropertyBlock(propertyBlock);
     }*/
}