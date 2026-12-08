
from abc import abstractmethod, ABCMeta

from transformers import pipeline, AutoProcessor, AutoModelForCausalLM


class Model(metaclass=ABCMeta):
    def __init__(self, model_id):
        self.model_id = model_id
        self._system_prompt = {"role": "system", "content": None}

    @property
    def system_prompt(self):
        return self._system_prompt["content"]

    @system_prompt.setter
    def system_prompt(self, value):
        self._system_prompt["content"] = value

    @abstractmethod
    def query(
        self,
        user_text,
        chat_template_kwargs={"enable_thinking": False},
        generate_kwargs={"max_new_tokens": 128},
        system_prompt=None
    ):
        """Query the model with a given system prompt and message from the user
        in order to generate a response.

        Parameters
        ----------
        user_text : str
            A string to include in the user prompt for the model.
        chat_template_kwargs : dict
            Additional keyword arguments to the processor's chat template
            methods.
        generate_kwargs : dict
            Additional keyword arguments to the model's response generation
            methods.
        system_prompt : dict | None
            A system prompt for the model. If None, uses the currently set
            system prompt.
        """
        pass

    @staticmethod
    def from_pretrained(model_id):
        if model_id.startswith("google/gemma-4"):
            return Gemma4Model(model_id)
        elif model_id.startswith("Qwen/Qwen3"):
            return Qwen3Model(model_id)
        elif model_id.startswith("meta-llama/Llama-3"):
            return Llama3Model(model_id)
        else:
            raise NotImplementedError(f"Model '{model_id}' is not supported.")


class MultimodalModel(Model):
    def __init__(self, model_id):
        super().__init__(model_id)

        self.processor = AutoProcessor.from_pretrained(model_id)
        self.model = AutoModelForCausalLM.from_pretrained(
            model_id,
            dtype="auto",
            device_map="auto"
        )


class Gemma4Model(MultimodalModel):
    def query(
        self,
        user_text,
        chat_template_kwargs={"enable_thinking": False},
        generate_kwargs={"max_new_tokens": 128},
        system_prompt=None
    ):
        if system_prompt is None:
            system_prompt = self._system_prompt

        # NOTE: We could use the pipeline API to run Gemma, but we'll follow
        # the more explicit steps described in the official docs instead.
        model_inputs = self.processor.apply_chat_template(
            [system_prompt, {"role": "user", "content": user_text}],
            tokenize=False,
            add_generation_prompt=True,
            **chat_template_kwargs
        )
        model_inputs = self.processor(
            text=model_inputs,
            return_tensors="pt"
        ).to(self.model.device)
        input_len = model_inputs["input_ids"].shape[-1]

        outputs = self.model.generate(
            **model_inputs,
            **generate_kwargs
        )

        response = self.processor.decode(
            outputs[0][input_len:],
            skip_special_tokens=False
        )
        response = self.processor.parse_response(response)
        return response["content"]


class Qwen3Model(MultimodalModel):
    def query(
        self,
        user_text,
        chat_template_kwargs={"enable_thinking": False},
        generate_kwargs={"max_new_tokens": 128},
        system_prompt=None
    ):
        if system_prompt is None:
            system_prompt = self._system_prompt

        # NOTE: There's no documentation for running Qwen 3 models with
        # transformers, so this is based on the approach for running Gemma 4,
        # with a few tweaks to make it work.
        model_inputs = self.processor.apply_chat_template(
            [system_prompt, {"role": "user", "content": user_text}],
            tokenize=False,
            add_generation_prompt=True,
            **chat_template_kwargs
        )
        model_inputs = self.processor(
            text=model_inputs,
            return_tensors="pt"
        ).to(self.model.device)
        # Qwen doesn't use the `mm_token_type_ids` key and the `.generate`
        # method raises an error if it's present. It's unclear why the
        # processor generates it.
        del model_inputs["mm_token_type_ids"]
        input_len = model_inputs["input_ids"].shape[-1]

        outputs = self.model.generate(
            **model_inputs,
            **generate_kwargs
        )

        return self.processor.decode(
            outputs[0][input_len:],
            # Don't include special tokens in output.
            skip_special_tokens=True
        )


class Llama3Model(Model):
    def __init__(self, model_id):
        super().__init__(model_id)

        self.pipe = pipeline("text-generation", model_id)

    def query(
        self,
        user_text,
        chat_template_kwargs={"enable_thinking": False},
        generate_kwargs={"max_new_tokens": 128},
        system_prompt=None
    ):
        if system_prompt is None:
            system_prompt = self._system_prompt

        # FIXME: This follows what we did for the first experiment with Llama,
        # but currently ignores `chat_template_kwargs`.
        history = self.pipe(
            [system_prompt, {"role": "user", "content": user_text}],
            **generate_kwargs
        )
        return history[0]["generated_text"][-1]["content"]
