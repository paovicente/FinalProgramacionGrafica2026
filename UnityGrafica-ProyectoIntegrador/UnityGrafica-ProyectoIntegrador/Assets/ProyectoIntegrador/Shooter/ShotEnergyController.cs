using System.Collections;
using UnityEngine;

public class ShotEnergyController : MonoBehaviour
{
    [Header("Referencias")]
    [SerializeField] private Renderer weaponRenderer;

    [Header("Velocidad del pulso")]
    [SerializeField] private float idlePulseSpeed = 2f;
    [SerializeField] private float chargePulseSpeed = 20f;
    [SerializeField] private float chargeDuration = 2f;

    [Header("Energia del disparo")]
    [SerializeField] private float shotIntensity = 20f;
    [SerializeField] private float recoveryDuration = 0.8f;

    [Header("Energia del personaje")]
    [SerializeField] private Renderer characterRenderer;

    [SerializeField] private float idleCharacterEnergy = 0.5f;
    [SerializeField] private float chargeCharacterEnergy = 3f;
    [SerializeField] private float shotCharacterEnergy = 9f;

    [Header("Alcance de la energia")]
    [SerializeField] private float idleRadius = 0.3f;
    [SerializeField] private float chargeRadius = 0.7f;
    [SerializeField] private float shotRadius = 1.2f;

    private float pulsePhase;
    private float currentPulseSpeed;
    private float currentShotIntensity;
    private float currentCharacterEnergy;
    private float currentRadius;

    private static readonly int OuterRadiusID =
        Shader.PropertyToID("_OuterRadius");

    private MaterialPropertyBlock characterPropertyBlock;
    private MaterialPropertyBlock propertyBlock;
    private Coroutine energyCoroutine;

    private static readonly int CharacterEnergyID =
        Shader.PropertyToID("_CharacterEnergy");

    private static readonly int ShotIntensityID =
        Shader.PropertyToID("_ShotIntensity");

    private static readonly int PulsePhaseID =
        Shader.PropertyToID("_PulsePhase");

    private void Awake()
    {
        propertyBlock = new MaterialPropertyBlock();

        currentPulseSpeed = idlePulseSpeed;
        currentShotIntensity = 0f;

        characterPropertyBlock = new MaterialPropertyBlock();
        currentCharacterEnergy = idleCharacterEnergy;

        currentRadius = idleRadius;
    }

    private void Update()
    {
        //acumular la fase del pulso
        pulsePhase += currentPulseSpeed * Time.deltaTime;

        //evitar que la fase crezca indefinidamente
        pulsePhase = Mathf.Repeat(
            pulsePhase, Mathf.PI * 2f
        );

        UpdateShader(); //arma

        UpdateCharacterShader(); //personaje
    }

    public void StartCharge()
    {
        if (energyCoroutine != null)
            StopCoroutine(energyCoroutine);

        energyCoroutine = StartCoroutine(AnimateCharge());
    }

    private IEnumerator AnimateCharge()
    {
        float elapsed = 0f;

        while (elapsed < chargeDuration)
        {
            elapsed += Time.deltaTime;

            float progress = Mathf.Clamp01(
                elapsed / chargeDuration
            );

            //aumentar progresivamente la velocidad
            currentPulseSpeed = Mathf.Lerp(
                idlePulseSpeed,
                chargePulseSpeed,
                progress
            );

            currentCharacterEnergy = Mathf.Lerp(
                idleCharacterEnergy,
                chargeCharacterEnergy,
                progress
            );

            currentRadius = Mathf.Lerp(
                idleRadius,
                chargeRadius,
                progress
            );

            yield return null;
        }

        currentPulseSpeed = chargePulseSpeed;
        currentCharacterEnergy = chargeCharacterEnergy;
        currentRadius = chargeRadius;

        energyCoroutine = null;
    }

    public void PlayShotEnergy()
    {
        if (energyCoroutine != null)
            StopCoroutine(energyCoroutine);

        energyCoroutine = StartCoroutine(AnimateEnergy());
    }

    private IEnumerator AnimateEnergy()
    {
        currentShotIntensity = shotIntensity;

        currentCharacterEnergy = shotCharacterEnergy;

        currentRadius = shotRadius;

        float elapsed = 0f;
        float initialSpeed = currentPulseSpeed;

        while (elapsed < recoveryDuration)
        {
            elapsed += Time.deltaTime;

            float progress = Mathf.Clamp01(
                elapsed / recoveryDuration
            );

            //disminuir la intensidad energetica
            currentShotIntensity = Mathf.Lerp(
                shotIntensity, 0f, progress
            );

            //recuperar la velocidad de reposo
            currentPulseSpeed = Mathf.Lerp(
                initialSpeed, idlePulseSpeed, progress
            );

            currentCharacterEnergy = Mathf.Lerp(
                shotCharacterEnergy,
                idleCharacterEnergy,
                progress
            );

            currentRadius = Mathf.Lerp(
                shotRadius,
                idleRadius,
                progress
            );

            yield return null;
        }

        currentShotIntensity = 0f;
        currentPulseSpeed = idlePulseSpeed;

        currentCharacterEnergy = idleCharacterEnergy;
        currentRadius = idleRadius;

        energyCoroutine = null;
    }

    private void UpdateShader()
    {
        weaponRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetFloat(
            PulsePhaseID, pulsePhase
        );

        propertyBlock.SetFloat(
            ShotIntensityID, currentShotIntensity
        );

        weaponRenderer.SetPropertyBlock(propertyBlock);
    }

    private void UpdateCharacterShader()
    {
        if (characterRenderer == null)
            return;

        characterRenderer.GetPropertyBlock(
            characterPropertyBlock
        );

        characterPropertyBlock.SetFloat(
            CharacterEnergyID,
            currentCharacterEnergy
        );

        characterPropertyBlock.SetFloat(
            OuterRadiusID,
            currentRadius
        );

        characterRenderer.SetPropertyBlock(
            characterPropertyBlock
        );
    }
}